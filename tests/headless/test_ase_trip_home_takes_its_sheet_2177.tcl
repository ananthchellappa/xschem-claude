# test_ase_trip_home_takes_its_sheet_2177.tcl -- issue 2177: after a trip of ASE-L to the design
# and back the window comes home on the sheet each level stood on: the block's symbol, a second
# schematic of the cell, with the mode (read-only or editable) of each level
# (doc/claude/issues/2177-*.md; the card
# `after-a-trip-of-ase-l-the-window-comes-home-on-the-blocks-schematic-where-you-went-into-its-symbol-or-another-view`).
#
# The user's steps: `e` on a block, View `symbol`, `OK` (the title says `<cell>.sym`), nothing
# edited; Results > `Highlight Non-Converged Nodes` in ASE-L: the title says `<cell>.sch`. The
# trip's way home (ase::hier_redescend, src/ase.tcl) went down by the instance's name alone.
# Now each level goes down the road it was entered by (ase::hier_level_road).
#
#   S*  per undo kind: the symbol, not edited; read-only as the form leaves it; with an unsaved
#       edit (right before, and the window is in the symbol's mode again); a saved edit and `u`
#       (the undo list is kept for a level that is a symbol too)
#   V*  a second schematic of the cell (the form's one-shot, as its commit sets it): not edited;
#       with an unsaved edit (right before, stays right); one level further down, with and
#       without an unsaved edit on the level between (the autosave file is not touched)
#   R*  the mode of a level on the way is the one it had, both ways round
#   Q*  a block whose `schematic` attribute names a file that is not there, entered through
#       its symbol or through a second schematic: home on that sheet, nothing asked
#   B*  the trip that parked the autosave and a bench its own work flagged; a bench with an
#       unsaved edit above the symbol
#   F*  the form's own scripted road (`hi_descend inst=x1 type=symbol`)
#   P*  what was right stays: a block entered plainly
#   U*  per undo kind: a copy of a bussed block (two copies and four, the first and the last,
#       its schematic, a second schematic, its symbol; two bussed levels one under the other;
#       the level `Yes` opened): the path's name of a copy (`xb[1]`) is led back to the
#       instance and the copy's number (ase::hier_level_inst), nothing is asked, an unsaved
#       edit of the copy is on the sheet after the trip
#   N*  ase::hier_level_road by itself
#   L*  (the session log on) the lines a trip from the symbol writes, and a replay of them
#   E*  (a display) the real entries in a session: Simulation > Netlist > `Recreate` and the
#       netlist itself, from the symbol, a second schematic and a copy of a bussed block;
#       Results > `Highlight Non-Converged Nodes` from an edited copy
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R12-G-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name ase_trip_home_takes_its_sheet_2177
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]

proc kind {k} { xschem undo_type memory ; xschem undo_type $k ; set ::undo_type $k }
# ASE-L's trip from where the window stands to the bench and back; `script` runs on the bench
proc trip {{script {list ok}}} { catch {ase::with_design_current $::TB $script} e ; return $e }
proc sel {inst} { xschem unselect_all ; xschem select instance [idx $inst] }
# the two roads of the form `Descend into ...`, as its commit takes them (hi_descend_finish)
proc insym {inst} { sel $inst ; set r [xschem descend_symbol] ; xschem unselect_all ; return $r }
proc inview {inst view} {
    sel $inst
    set ::hi_descend_view_path [file join $::scratch $view]
    set r [xschem descend -fallback]
    set ::hi_descend_view_path {}
    xschem unselect_all
    return $r
}
proc inplain {inst} { sel $inst ; set r [xschem descend -fallback] ; xschem unselect_all ; return $r }
# into ONE copy of a bussed block, as the form's commit goes (the copy's number, 1 the leftmost)
proc incopy {inst copy} { sel $inst ; set r [xschem descend -fallback $copy] ; xschem unselect_all ; return $r }
proc incopyview {inst copy view} {
    sel $inst
    set ::hi_descend_view_path [file join $::scratch $view]
    set r [xschem descend -fallback $copy]
    set ::hi_descend_view_path {}
    xschem unselect_all
    return $r
}
# level, sheet, wires, the `*`, read-only and the path, in one line
proc sb {} { return "[at] w=[xschem get wires] mod=[xschem get modified] ro=[xschem get readonly] path=[xschem get sch_path]" }
# the editor's form `input instance number ... to descend into` (a bussed block): counted
rename input_line input_line_2177
proc input_line {args} { incr ::forms ; return 1 }
set ::forms 0
# what a designer reads: level and sheet, devices, wires, the `*`, read-only, the window's mode
proc st {} { list [at] [xschem get instances] [xschem get wires] [xschem get modified] [xschem get readonly] [xschem get netlist_type] }
proc walk {keys} {
    set o {}
    foreach k $keys {
        if {$k eq {u}} { ukey } else { Ukey }
        lappend o [list $k [xschem get wires] [lindex [at] 1]]
    }
    return $o
}
proc home {} {
    set g 0
    while {[xschem get currsch] > 0 && [incr g] < 9} { xschem set_modify 0 ; xschem go_back 0 }
    xschem set_modify 0
}
proc begin {K {dro 0}} { start ; kind $K ; set ::descend_readonly $dro ; set ::asks 0 ; set ::answer no ; set ::forms 0 }
# the question of a way down into a block whose attribute names a missing file: counted
rename ask_save ask_save_2177
proc ask_save {args} { incr ::asks ; return $::answer }
set ::asks 0 ; set ::answer no

# a second schematic of blk (one wire more, and x2 of blk2 in it), and blk2
set BLK [file join $scratch blk.sch]
set SYM [file join $scratch blk.sym]
set ALT [file join $scratch alt.sch]
set BLK0 [rbin $BLK]
set SYM0 [rbin $SYM]
file copy -force $BLK [file join $scratch blk2.sch]
wfile [file join $scratch blk2.sym] [string map {name=x1 name=x2} $SYM0]
proc wbin {p body} { set f [open $p w] ; fconfigure $f -translation binary ; puts -nonewline $f $body ; close $f }
wbin $ALT "${BLK0}N 900 900 1000 900 {lab=ALT}\nC {colib/blk2.sym} 500 0 0 0 {name=x2}\n"

foreach K {disk memory} {
    group S-$K {
        begin $K ; insym x1
        set before [st]
        set r [trip]
        check "G2177-S1-$K into the block's symbol, nothing edited, ASE-L's trip: the window is in the symbol again, in the symbol's mode, nothing asked" \
            [list $r [st] $before $::asks] {ok {{1 blk.sym} 0 0 0 0 symbol} {{1 blk.sym} 0 0 0 0 symbol} 0}
        home
        begin $K ; insym x1 ; xschem set readonly 1 ; xschem set_modify 0
        trip
        check "G2177-S2-$K ...opened read-only, as the form leaves it: read-only in the symbol again" \
            [st] {{1 blk.sym} 0 0 0 1 symbol}
        home
        begin $K ; insym x1 ; xschem wire 300 300 400 300
        trip
        check "G2177-S3-$K an unsaved edit in the symbol: home with the edit and its mark as before, and the window is in the symbol's mode again; u, u, U walk the edit" \
            [list [st] [walk {u u U}]] {{{1 blk.sym} 0 1 1 0 symbol} {{u 0 blk.sym} {u 0 blk.sym} {U 1 blk.sym}}}
        home
        begin $K ; insym x1 ; xschem wire 300 300 400 300 ; xschem save
        trip
        set got [list [st] [walk {u u U}]]
        home ; wbin $SYM $SYM0
        check "G2177-S4-$K an edit drawn and saved in the symbol, the trip: the undo list is kept for a level that is a symbol too: `u` takes the saved edit back, `U` draws it again" \
            $got {{{1 blk.sym} 0 1 0 0 symbol} {{u 0 blk.sym} {u 0 blk.sym} {U 1 blk.sym}}}
    }
    group V-$K {
        begin $K ; inview x1 alt.sch
        set before [st]
        set r [trip]
        check "G2177-V1-$K into a second schematic of the cell, nothing edited, the trip: the window is on that schematic again, nothing asked" \
            [list $r [st] $before $::asks] {ok {{1 alt.sch} 4 3 0 0 spice} {{1 alt.sch} 4 3 0 0 spice} 0}
        home
        begin $K ; inview x1 alt.sch ; xschem wire 300 300 400 300
        trip
        check "G2177-V2-$K ...with an unsaved edit there: home with the edit, and u, u, U walk it (right before the cure, stays right)" \
            [list [st] [walk {u u U}]] {{{1 alt.sch} 4 4 1 0 spice} {{u 3 alt.sch} {u 3 alt.sch} {U 4 alt.sch}}}
        home
        begin $K ; inview x1 alt.sch ; inplain x2
        trip
        set deep [st]
        xschem go_back 0
        check "G2177-V3-$K down through the second schematic and one block further: home on the lower sheet, and the user's own way up shows the second schematic, not the default one" \
            [list $deep [st]] {{{2 blk2.sch} 3 2 0 0 spice} {{1 alt.sch} 4 3 0 0 spice}}
        home
        begin $K ; inview x1 alt.sch ; xschem wire 300 300 400 300 ; inplain x2
        set bak [file join $scratch alt~.sch]
        set b0 [expr {[file exists $bak] ? [rbin $bak] : {nofile}}]
        trip
        set deep [st]
        set same [expr {[file exists $bak] && [rbin $bak] eq $b0}]
        xschem go_back 0
        check "G2177-V4-$K an unsaved edit in the second schematic, then one block further, the trip: the way up shows the second schematic with the edit and its mark; its autosave file was not touched by the trip" \
            [list $deep [st] $same] {{{2 blk2.sch} 3 2 0 0 spice} {{1 alt.sch} 4 4 1 0 spice} 1}
        home
    }
    group R-$K {
        # blk holds x2 only for the length of this group
        wbin $BLK "${BLK0}C {colib/blk2.sym} 500 0 0 0 {name=x2}\n"
        begin $K 1 ; inplain x1
        set was [xschem get readonly]
        xschem set readonly 0 ; inplain x2
        trip
        xschem go_back 0
        check "G2177-R1-$K levels open read-only (`descend_readonly`), the block made editable, then one block further, the trip: up again the block is still editable" \
            [list $was [at] [xschem get readonly]] {1 {1 blk.sch} 0}
        home
        begin $K 0 ; inplain x1 ; xschem set readonly 1 ; xschem set_modify 0 ; inplain x2
        trip
        xschem go_back 0
        check "G2177-R2-$K levels open editable, the block read-only as the form leaves it, then one block further, the trip: up again the block is still read-only" \
            [list [at] [xschem get readonly]] {{1 blk.sch} 1}
        home
        wbin $BLK $BLK0
    }
    group Q-$K {
        begin $K
        xschem instance colib/blk.sym 700 0 0 0 {name=x9 schematic=colib/gone.sch}
        insym x9
        set in [list [at] $::asks]
        set ::asks 0
        set r [trip]
        check "G2177-Q1-$K a block whose attribute names a missing file, entered through its symbol: the trip comes home in the symbol and asks nothing (the question was about a schematic nobody went into)" \
            [list $in $r $::asks [at] [xschem get netlist_type]] {{{1 blk.sym} 0} ok 0 {1 blk.sym} symbol}
        home
        begin $K
        xschem instance colib/blk.sym 700 0 0 0 {name=x9 schematic=colib/gone.sch}
        inview x9 alt.sch
        set in [list [at] $::asks]
        set ::asks 0
        set r [trip]
        check "G2177-Q2-$K ...entered through a second schematic picked in the form: home on that schematic, nothing asked" \
            [list $in $r $::asks [at]] {{{1 alt.sch} 0} ok 0 {1 alt.sch}}
        home
    }
    group B-$K {
        begin $K ; insym x1
        set r [trip {xschem wire 2000 2000 2100 2000 ; list [xschem get modified] $::autosave_backup}]
        set here [st]
        xschem go_back 0
        check "G2177-B1-$K the trip that parked the autosave, its own work flags the bench: the way home into the symbol is not stopped; the user's way up reads the saved bench, as from a plain block" \
            [list $r $here [at] [xschem get wires] [xschem get modified] [beside]] {{1 0} {{1 blk.sym} 0 0 0 0 symbol} {0 tb.sch} 3 0 {}}
        home
        begin $K ; xschem wire 2000 2000 2100 2000 ; insym x1
        set r [trip {list [xschem get wires] [xschem get modified]}]
        set here [st]
        xschem go_back 0
        check "G2177-B2-$K an unsaved wire on the bench, then into the symbol, the trip (it carries the bench's edit): home in the symbol; up again the bench has its wire and its mark, in the schematic's mode" \
            [list $r $here [at] [xschem get wires] [xschem get modified] [xschem get netlist_type]] {{4 1} {{1 blk.sym} 0 0 0 0 symbol} {0 tb.sch} 4 1 spice}
        home
    }
    group P-$K {
        begin $K ; inplain x1 ; xschem wire 300 300 400 300
        set before [st]
        set r [trip]
        check "G2177-P1-$K a block entered plainly, a wire, the trip: home as before, nothing asked, and `u` takes the wire back" \
            [list $r [expr {[st] eq $before}] $before $::asks [walk {u U}]] {ok 1 {{1 blk.sch} 3 3 1 0 spice} 0 {{u 2 blk.sch} {U 3 blk.sch}}}
        home
    }
    group U-$K {
        # for the length of this group the saved bench holds four bussed blocks (two copies, four
        # copies, two whose `schematic` attribute names a file that is not there, and a bus of
        # ONE copy, xw[0:0]) and blk holds a bussed block of its own (xc[1:0] of blk2)
        wbin $TB "${TB0}C {colib/blk.sym} 900 0 0 0 {name=xb\[1:0\]}\nC {colib/blk.sym} 1100 0 0 0 {name=xq\[3:0\]}\nC {colib/blk.sym} 1300 0 0 0 {name=xo\[1:0\] schematic=colib/gone.sch}\nC {colib/blk.sym} 1500 0 0 0 {name=xw\[0:0\]}\n"
        wbin $BLK "${BLK0}C {colib/blk2.sym} 500 0 0 0 {name=xc\[1:0\]}\n"
        set o {}
        foreach {inst copy} {xb[1:0] 1 xb[1:0] 2 xq[3:0] 1 xq[3:0] 3 xq[3:0] 4} {
            foreach road {P V} {
                begin $K
                if {$road eq {P}} { incopy $inst $copy } else { incopyview $inst $copy alt.sch }
                set before [sb]
                set r [trip]
                lappend o "$road:[lindex [at] 1]:[xschem get sch_path]:[expr {$r eq {ok} && [sb] eq $before ? {home} : {MOVED}}]:$::asks:$::forms"
                home
            }
        }
        check "G2177-U1-$K a copy of a bussed block (two copies and four; the first, one between and the last), its schematic and a second schematic, nothing edited: the trip comes home in THAT copy on that sheet, nothing asked, the form of the copy's number not opened" \
            [join $o { }] {P:blk.sch:.xb[1].:home:0:0 V:alt.sch:.xb[1].:home:0:0 P:blk.sch:.xb[0].:home:0:0 V:alt.sch:.xb[0].:home:0:0 P:blk.sch:.xq[3].:home:0:0 V:alt.sch:.xq[3].:home:0:0 P:blk.sch:.xq[1].:home:0:0 V:alt.sch:.xq[1].:home:0:0 P:blk.sch:.xq[0].:home:0:0 V:alt.sch:.xq[0].:home:0:0}
        check "G2177-U1b-$K ...and the scope that keeps the cleared selection out of the session log is closed again after those trips" \
            [xschem get actionlog_suppress] 0
        begin $K ; incopy {xb[1:0]} 2 ; xschem wire 300 300 400 300
        set before [sb]
        set r [trip]
        check "G2177-U2-$K an unsaved wire in the last copy of two, the trip: the wire is on the sheet with its mark, in that copy; `u` takes it back, `U` draws it again" \
            "$r | [sb] | same=[expr {[sb] eq $before}] | $::asks $::forms | [walk {u U}]" \
            {ok | 1 blk.sch w=3 mod=1 ro=0 path=.xb[0]. | same=1 | 0 0 | {u 2 blk.sch} {U 3 blk.sch}}
        home
        begin $K ; incopyview {xq[3:0]} 4 alt.sch ; xschem wire 300 300 400 300
        set before [sb]
        set bak [file join $scratch alt~.sch]
        set b0 [expr {[file exists $bak] ? [rbin $bak] : {nofile}}]
        set r [trip]
        set kept [expr {[file exists $bak] && [rbin $bak] eq $b0}]
        check "G2177-U3-$K ...in the last copy of four, on a second schematic: home on that schematic in that copy with the wire and its mark; its autosave file was not touched; `u` and `U` walk the wire" \
            "$r | [sb] | same=[expr {[sb] eq $before}] | $::asks $::forms | autosave-same=$kept | [walk {u U}]" \
            {ok | 1 alt.sch w=4 mod=1 ro=0 path=.xq[0]. | same=1 | 0 0 | autosave-same=1 | {u 3 alt.sch} {U 4 alt.sch}}
        home
        begin $K ; incopy {xb[1:0]} 2 ; xschem wire 300 300 400 300 ; incopy {xc[1:0]} 1 ; xschem wire 300 300 400 300
        set r [trip]
        set deep [sb]
        xschem go_back 0
        check "G2177-U4-$K two bussed levels one under the other, an unsaved wire in each: home in the lower copy with its wire; the way up shows the upper copy with its wire and its mark" \
            "$r | $deep | [sb] | $::asks $::forms" \
            {ok | 2 blk2.sch w=3 mod=1 ro=0 path=.xb[0].xc[1]. | 1 blk.sch w=3 mod=1 ro=0 path=.xb[0]. | 0 0}
        home
        begin $K ; incopyview {xq[3:0]} 4 alt.sch ; xschem set readonly 1 ; xschem set_modify 0 ; inplain x2
        set r [trip]
        set deep [sb]
        xschem go_back 0
        check "G2177-U5-$K a copy on a second schematic, read-only as the form leaves it, as a level ON THE WAY (one block further down): the way up shows that copy on the second schematic, still read-only" \
            "$r | $deep | [sb] | $::asks $::forms" \
            {ok | 2 blk2.sch w=2 mod=0 ro=0 path=.xq[0].x2. | 1 alt.sch w=3 mod=0 ro=1 path=.xq[0]. | 0 0}
        home
        begin $K ; set ::answer yes ; incopy {xo[1:0]} 2
        set in [at]
        set ::asks 0 ; set ::answer no
        set r [trip]
        check "G2177-U6-$K a bussed block whose attribute names a missing file, its copy entered with `Yes` (the cell's own schematic; without a display that sheet is taken unasked): the trip comes home in that copy and asks nothing (`No` would leave the window on the bench)" \
            "$in | $r | [sb] | $::asks $::forms" \
            {1 blk.sch | ok | 1 blk.sch w=2 mod=0 ro=0 path=.xo[0]. | 0 0}
        home
        begin $K ; insym {xb[1:0]} ; xschem wire 300 300 400 300
        set r [trip]
        check "G2177-U7-$K the symbol of a bussed block, an unsaved wire in it: home in the symbol with the wire, and the form of the copy's number is not opened in the middle of the trip" \
            "$r | [sb] | $::asks $::forms" \
            {ok | 1 blk.sym w=1 mod=1 ro=0 path=.xb[1:0]. | 0 0}
        home
        begin $K
        check "G2177-U8-$K ase::hier_level_inst: a block that is not bussed and the whole name of a bussed one are their own (number 0); the path's name of a copy is led back to its instance and its number; a name nobody has answers nothing" \
            [list [ase::hier_level_inst x1] [ase::hier_level_inst {xb[1:0]}] [ase::hier_level_inst {xb[1]}] [ase::hier_level_inst {xb[0]}] \
                  [ase::hier_level_inst {xq[3]}] [ase::hier_level_inst {xq[0]}] [ase::hier_level_inst {xo[0]}] [ase::hier_level_inst {xz[0]}] \
                  [ase::hier_level_inst {xw[0]}] [ase::hier_level_inst {xw[0:0]}]] \
            [list {x1 0} [list {xb[1:0]} 0] [list {xb[1:0]} 1] [list {xb[1:0]} 2] [list {xq[3:0]} 1] [list {xq[3:0]} 4] [list {xo[1:0]} 2] {} \
                  [list {xw[0:0]} 1] [list {xw[0:0]} 0]]
        home
        # a bus of ONE copy: the path's name (`xw[0]`) is not the instance's own (`xw[0:0]`) either
        set o {}
        foreach road {P V} {
            begin $K
            if {$road eq {P}} { incopy {xw[0:0]} 1 } else { incopyview {xw[0:0]} 1 alt.sch }
            xschem wire 300 300 400 300
            set before [sb]
            set r [trip]
            lappend o "$road:$r:[sb]:same=[expr {[sb] eq $before}]:$::asks:$::forms:[walk {u U}]"
            home
        }
        check "G2177-U9-$K a bus of ONE copy (`xw\[0:0\]`), an unsaved wire in its one copy, on its schematic and on a second schematic, the trip: home in that copy on that sheet with the wire and its mark, nothing asked, the form of the copy's number not opened; `u` takes the wire back, `U` draws it again" \
            [join $o { ; }] {P:ok:1 blk.sch w=3 mod=1 ro=0 path=.xw[0].:same=1:0:0:{u 2 blk.sch} {U 3 blk.sch} ; V:ok:1 alt.sch w=4 mod=1 ro=0 path=.xw[0].:same=1:0:0:{u 3 alt.sch} {U 4 alt.sch}}
        home
        wbin $TB $TB0 ; wbin $BLK $BLK0
    }
}
kind disk

group F {
    begin disk ; sel x1
    set r [hi_descend inst=x1 type=symbol]
    set before [st]
    trip
    check "G2177-F1 the form's own scripted road (`hi_descend inst=x1 type=symbol`: read-only): the trip comes home in the symbol, read-only" \
        [list $r $before [st]] {1 {{1 blk.sym} 0 0 0 1 symbol} {{1 blk.sym} 0 0 0 1 symbol}}
    home
}

group N {
    begin disk
    set want [xschem get_sch_from_sym x1]
    check "G2177-N1 ase::hier_level_road: the sheet the plain way names is `plain`; the block's symbol `symbol`; another schematic that is there `view`; a file that is not there, no record, and a symbol that is not this block's are `plain`" \
        [list [ase::hier_level_road x1 $BLK $want] [ase::hier_level_road x1 $SYM $want] [ase::hier_level_road x1 $ALT $want] \
              [ase::hier_level_road x1 [file join $scratch gone.sch] $want] [ase::hier_level_road x1 {} $want] \
              [ase::hier_level_road x1 [file join $scratch blk2.sym] $want] [ase::hier_level_road x1 $ALT {}]] \
        {plain symbol view plain plain plain plain}
    home
}

group L {
    set log {}
    catch {set log [xschem get actionlog_filename]}
    if {$log eq {} || ![file exists $log]} {
        puts "skip: G2177-L1 the session log's lines of a trip from the symbol (the session log is off on this arm: run with --logdir)"
    } else {
        begin disk ; insym x1
        set n0 [llength [split [rbin $log] \n]]
        trip
        set new {}
        foreach l [lrange [split [rbin $log] \n] [expr {$n0 - 1}] end] {
            if {[string match {xschem go_back*} $l] || [string match {xschem descend*} $l]} { lappend new $l }
        }
        check "G2177-L1 the session log of a trip from the symbol holds the way up and the way down INTO THE SYMBOL by the block's name" \
            $new {{xschem go_back 0} {xschem descend_symbol -inst x1}}
        home
        # a session through the form's own commit: into the symbol, then the trip; its lines of
        # the log are then replayed on the bench as it is saved
        begin disk
        set n0 [llength [split [rbin $log] \n]]
        hi_descend_current x1 [list symbol symbol {}] 1 edit
        xschem unselect_all
        trip
        set ends [at]
        set lines [lrange [split [rbin $log] \n] [expr {$n0 - 1}] end]
        set moves {}
        foreach l $lines {
            if {[string match {xschem go_back*} $l] || [string match {xschem descend*} $l]} { lappend moves $l }
        }
        home
        fresh
        set sess [file join $scratch sess_2177.log]
        wbin $sess [join $lines \n]
        set rr [replay_action_log_run $sess]
        set got [list $moves $ends $rr [at]]
        home
        file delete -force $sess
        check "G2177-L2 ...and a REPLAY of the session's lines (into the symbol by the form, then the trip) ends where the session ended: in the symbol" \
            $got {{{xschem descend_symbol -inst x1} {xschem go_back 0} {xschem descend_symbol -inst x1}} {1 blk.sym} 1 {1 blk.sym}}
        # a copy of a bussed block, and a selection standing on the bench when the way home
        # starts (the trip's own work selects RD): the way down into the copy clears it
        wbin $TB "${TB0}C {colib/blk.sym} 900 0 0 0 {name=xb\[1:0\]}\n"
        begin disk ; incopy {xb[1:0]} 2
        set n0 [llength [split [rbin $log] \n]]
        set r [trip {xschem select instance RD fast ; list ok}]
        set new {}
        foreach l [lrange [split [rbin $log] \n] [expr {$n0 - 1}] end] {
            if {[string match {xschem *} $l]} { lappend new $l }
        }
        set got [list $r [xschem get sch_path] $new]
        home
        wbin $TB $TB0
        # issue 2234: the way down's line holds the bussed block's name as a name and names the copy
        check "G2177-L3 the session log of a trip from a copy of a bussed block, a selection standing on the bench when the way home starts: home in the copy, and the trip wrote the two lines a block that is not bussed writes (no line for the selection it cleared), the way down's with the block's name in braces and the copy" \
            $got [list ok {.xb[0].} [list {xschem go_back 0} {xschem descend -inst {xb[1:0]} -copy 2}]]
    }
}

if {!$GUI} {
    puts "skip: G2177-E rows need a display (the ASE-L session window and the doors of its menus)"
} else {
    group E {
        # a real session on a bench of its own in the user's library layout (as group D of
        # test_undo_kept_across_ase_trip_2118): the block has a second schematic view, the
        # bench holds it once (x1) and bussed (xb[1:0])
        start
        set mlib [file join $scratch mlib]
        file mkdir [file join $mlib bench schematic] [file join $mlib mblk schematic] [file join $mlib mblk symbol] [file join $mlib mblk schematic_alt]
        wfile [file join $mlib bench schematic bench.sch] "$head
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -30 0 0 {name=l1 lab=IN}
C {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}
C {devices/res} 350 0 0 0 {name=RD value=9k}
C {devices/lab_pin} 350 -30 0 0 {name=l9 lab=IN}
C {devices/lab_pin} 350 30 0 0 {name=l10 lab=0}
C {mlib/mblk} 500 0 0 0 {name=x1}
C {mlib/mblk} 800 0 0 0 {name=xb\[1:0\]}
C {devices/lab_pin} 460 0 0 0 {name=l5 lab=IN}
C {devices/lab_pin} 540 0 2 0 {name=l6 lab=0}"
        wbin [file join $mlib mblk schematic mblk.sch] $BLK0
        wbin [file join $mlib mblk schematic_alt mblk.sch] "${BLK0}N 900 900 1000 900 {lab=ALT}\n"
        wbin [file join $mlib mblk symbol mblk.sym] $SYM0
        library_new_view mlib bench ngspice_state1 ngspice_state1
        set ::gkey [ase::session_key mlib bench ngspice_state1]
        ase::session_open $::gkey [file normalize [xschem cellview_path mlib/bench ngspice_state1]]
        set sst [ase::session_state $::gkey]
        dict set sst rundir [file join $scratch mrun]
        dict set sst analyses {{type op enabled 1}}
        ase::session_update $::gkey $sst
        ase::open_state mlib bench ngspice_state1
        update
        ase::ui::design_window $::gkey
        update
        xschem set readonly 0
        set ::descend_readonly 0
        # level, view folder and file, read-only, the `*`, wires, the path
        proc whereat {} { return "[xschem get currsch] [file tail [file dirname [xschem get schname]]]/[file tail [xschem get schname]] ro=[xschem get readonly] mod=[xschem get modified] w=[xschem get wires] [xschem get sch_path]" }
        # the way down through the form's own list of views and its commit
        proc goin {inst view copy mode} {
            hi_descend_current $inst [lsearch -inline -index 0 [hi_descend_enum_views $inst] $view] $copy $mode
            xschem unselect_all
        }
        set ::trips 0
        rename ase::with_design_current ase::with_design_current_2177
        proc ase::with_design_current {dpath script} { incr ::trips ; return [uplevel 1 [list ase::with_design_current_2177 $dpath $script]] }
        foreach {ename escript} {Recreate {ase::ui::do_netlist_recreate $::gkey} netlist {ase::netlist [ase::session_state $::gkey]}} {
            set o {}
            foreach {inst view copy mode} {x1 symbol 1 readonly x1 schematic_alt 1 edit xb[1:0] schematic 2 edit xb[1:0] schematic_alt 1 readonly xb[1:0] symbol 1 edit} {
                goin $inst $view $copy $mode
                set a [whereat] ; set ::trips 0 ; set ::forms 0
                catch {uplevel #0 $escript}
                update
                lappend o "[expr {[whereat] eq $a ? {home} : {MOVED}}]:[whereat]:$::trips:$::forms"
                home
            }
            check "G2177-E-$ename the real entry ($ename) in a session, from the symbol (read-only), a second schematic, the last copy of a bussed block, its first copy on a second schematic (read-only) and its symbol: ONE trip each, home on the same sheet in the same mode, the form of the copy's number not opened" \
                [join $o { ; }] \
                {home:1 symbol/mblk.sym ro=1 mod=0 w=0 .x1.:1:0 ; home:1 schematic_alt/mblk.sch ro=0 mod=0 w=3 .x1.:1:0 ; home:1 schematic/mblk.sch ro=0 mod=0 w=2 .xb[0].:1:0 ; home:1 schematic_alt/mblk.sch ro=1 mod=0 w=3 .xb[1].:1:0 ; home:1 symbol/mblk.sym ro=0 mod=0 w=0 .xb[1:0].:1:0}
        }
        # After the netlists above (issue 2118's comparison leaves the netlister's names in the
        # wires out, so the list is kept while a highlight stands, as in this session): the log of a run that
        # names a node that did not converge, answered by stand-ins
        rename ::ase::ui::conv_logtext ::ase::ui::conv_logtext_2177
        rename ::ase::ui::conv_failing ::ase::ui::conv_failing_2177
        proc ::ase::ui::conv_logtext {key} { return {a log} }
        proc ::ase::ui::conv_failing {key} { return [list in] }
        goin {xb[1:0]} schematic_alt 2 edit
        xschem wire 300 300 400 300
        set a [whereat] ; set ::trips 0 ; set ::forms 0
        set rc [catch {ase::ui::conv_highlight_door $::gkey} e]
        update
        set got "$rc | [expr {[whereat] eq $a ? {home} : {MOVED}}] | [whereat] | $::trips $::forms | [walk {u U}]"
        check "G2177-E-Highlight Results > `Highlight Non-Converged Nodes` (its door) from the last copy of a bussed block on a second schematic, a wire drawn and not saved: home in that copy with the wire and its mark; `u` takes the wire back, `U` draws it again" \
            $got {0 | home | 1 schematic_alt/mblk.sch ro=0 mod=1 w=4 .xb[0]. | 1 0 | {u 3 mblk.sch} {U 4 mblk.sch}}
        home
        # the designer's ordinary flow, three times over through the three real entries: a wire
        # in the block, File > Save, Simulation > Netlist > `Recreate`; a wire, File > Save, the
        # netlist itself; a wire (not saved), Results > `Highlight Non-Converged Nodes`
        set MSCH [file join $mlib mblk schematic mblk.sch]
        # every netlist file the session wrote (its run directory), as one text
        proc nltext {} {
            set t {}
            foreach f [lsort [concat [glob -nocomplain -directory [file join $::scratch mrun] *.spice] [glob -nocomplain -directory [file join $::scratch mrun] */*.spice]]] { append t [rbin $f] }
            return $t
        }
        proc usaid {} {
            xschem statusmsg MARK ; set w0 [xschem get wires] ; ukey ; set t [xschem get statusmsg]
            return "[expr {[xschem get wires] - $w0}]:[expr {[string match {Undo: nothing to take back*} $t] ? $t : {quiet}}]"
        }
        foreach K {disk memory} {
            kind $K
            goin x1 schematic 1 edit
            set o {}
            xschem wire 300 300 400 300 ; xschem save
            catch {ase::ui::do_netlist_recreate $::gkey} ; update
            lappend o [usaid] ; Ukey
            xschem wire 300 320 400 320 ; xschem save
            catch {ase::netlist [ase::session_state $::gkey]} ; update
            lappend o [usaid] ; Ukey
            # a wire that has another attribute too; and the session's netlist before the `u`
            # against the one after `u`, `U` and File > Save
            xschem wire 300 360 400 360 -1 {bus=true} ; xschem save
            catch {ase::ui::do_netlist_recreate $::gkey} ; update
            set n1 [nltext]
            lappend o [usaid] ; Ukey ; xschem save
            catch {ase::ui::do_netlist_recreate $::gkey} ; update
            set n2 [nltext]
            xschem wire 300 340 400 340
            catch {ase::ui::conv_highlight_door $::gkey} ; update
            lappend o [usaid]
            set at [whereat]
            home
            wbin $MSCH $BLK0
            check "G2177-E-flow-$K the designer's ordinary flow in a session: a wire in the block, File > Save, `Recreate`, `u`; a wire, File > Save, the netlist, `u`; a wire with another attribute (`bus=true`), File > Save, `Recreate`, `u`; a wire, `Highlight Non-Converged Nodes`, `u`: each `u` takes its wire back and says nothing (the netlister's names in the wires do not give the undo list up)" \
                [list $o [lindex [split $at { }] 1]] {{-1:quiet -1:quiet -1:quiet -1:quiet} schematic/mblk.sch}
            check "G2177-E-flow-$K-netlist ...and after `u`, `U` and File > Save the session's netlist is the one written before the `u`, byte for byte" \
                [list [expr {[string length $n1] > 50}] [expr {$n1 eq $n2}]] {1 1}
        }
        kind disk
        rename ::ase::ui::conv_logtext {} ; rename ::ase::ui::conv_logtext_2177 ::ase::ui::conv_logtext
        rename ::ase::ui::conv_failing {} ; rename ::ase::ui::conv_failing_2177 ::ase::ui::conv_failing
        rename ase::with_design_current {} ; rename ase::with_design_current_2177 ase::with_design_current
        home
        catch {ase::ui::close_window $::gkey}
        catch {ase::session_close $::gkey}
        update
        file delete -force $mlib [file join $scratch mrun]
    }
}

rename input_line {} ; rename input_line_2177 input_line
file delete -force $ALT [file join $scratch blk2.sch] [file join $scratch blk2.sym]
wbin $BLK $BLK0 ; wbin $SYM $SYM0 ; wbin $TB $TB0
finish
