# test_way_down_not_a_schematic_2010.tcl -- issue 2010: the way down into a block whose
# schematic file is there and is not a schematic is refused like a missing file, with a
# sentence that says the file is not a schematic (doc/claude/issues/2010-*.md; the card
# `way-down-into-a-file-that-is-not-a-schematic-shows-an-empty-sheet`).
#
# The user's steps: a block whose schematic file is there, can be read and is not a
# schematic (a text, a folder), `e`: the window went one level down onto an empty sheet
# under that file's name, and nothing was said.
#
#   T*  a text file: every door refuses, the window as it was, the sentence, its short
#       form, no box before a refusal that is sure
#   U*  the refusal is no step of the undo list
#   L*  inside a block, one level down
#   D*  a folder
#   E*  what can be a schematic goes down as before: an empty file, a header alone,
#       comments alone, a sheet of an older version with no header, an attribute that
#       names a symbol file
#   A*  the file a `schematic` attribute names: a text, a folder, a file that cannot be
#       read; the sentence says the attribute names it
#   split, late  two shapes of a sheet that the loader reads go down as before
#   S*  the editor's test and the one the doors ask before a box agree on a table
#   C*  the cures the sentence names, followed
#   K*  the scripted verb with no fallback is as it was
#
# Seen red on the code before the cure: see the receipt
# doc/claude/left_1915_batch/receipts/R9-D-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name way_down_not_a_schematic_2010
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]

set made {}
proc cell {name} {
    file copy -force [file join $::scratch blk.sym] [file join $::scratch $name.sym]
    lappend ::made [file join $::scratch $name.sym] [file join $::scratch $name.sch]
}
foreach c {txt dirb empty hdr cmt old tbl split late nosuchsch} { cell $c }
set TXT [file join $scratch txt.sch]
wfile $TXT "This is a note about the block.\nIt is not a schematic."
file mkdir [file join $scratch dirb.sch]
close [open [file join $scratch empty.sch] w]
wfile [file join $scratch hdr.sch] "v {xschem version=3.4.8RC file_version=1.3}"
wfile [file join $scratch cmt.sch] "# a sheet to be drawn\n# nothing yet"
wfile [file join $scratch old.sch] "G {}\nV {}\nS {}\nE {}\nN 100 -100 100 -30 {}\nC {devices/res} 100 0 0 0 {name=R1 value=1k}"
# two shapes the loader reads: a record's letter on one line and its brace or its numbers on the
# next; a sheet that begins after more than 64 KiB of other text
wfile [file join $scratch split.sch] "v\n{xschem version=3.4.8RC file_version=1.3}\nG\n{}\nN\n100 -100 100 -30 {}\nC\n{devices/res} 100 0 0 0 {name=R1 value=1k}"
wfile [file join $scratch late.sch] "[string repeat "* a long preface line of a tool that wrote this file, not a record\n" 1100][rbin [file join $scratch blk.sch]]"
# a schematic that cannot be read, for the attribute to name
set NOREAD [file join $scratch noread.sch]
file copy -force [file join $scratch blk.sch] $NOREAD
file attributes $NOREAD -permissions 0000
lappend made $NOREAD
set BLK2 [file join $scratch blk2.sch]
file copy -force [file join $scratch blk.sch] $BLK2
set NOTES [file join $scratch notes.txt]
wfile $NOTES "* a netlist\n.subckt blk A B\n.ends"
lappend made $BLK2 $NOTES
set TBL [file join $scratch tbl.sch]

rename ciw_echo ciw_echo_2010
proc ciw_echo {args} { lappend ::said [lindex $args 0] ; return }
proc said {pat} { return [llength [lsearch -all -regexp $::said $pat]] }
set ::boxes 0
foreach b {alert_ tk_messageBox} {
    if {[info commands $b] ne {}} {
        rename $b ${b}_2010
        proc $b {args} { incr ::boxes ; return ok }
    }
}
proc bench {} {
    fresh
    xschem instance colib/txt.sym 700 0 0 0 {name=xt}
    xschem instance colib/dirb.sym 900 0 0 0 {name=xd}
    xschem instance colib/empty.sym 1100 0 0 0 {name=xe}
    xschem instance colib/hdr.sym 1300 0 0 0 {name=xh}
    xschem instance colib/cmt.sym 1500 0 0 0 {name=xc}
    xschem instance colib/old.sym 1700 0 0 0 {name=xo}
    xschem instance colib/blk.sym 1900 0 0 0 {name=xy schematic=colib/blk.sym}
    xschem instance colib/blk.sym 2100 0 0 0 {name=xn schematic=colib/notes.txt}
    xschem instance colib/tbl.sym 2300 0 0 0 {name=xq}
    xschem instance colib/split.sym 2500 0 0 0 {name=xsp}
    xschem instance colib/late.sym 2700 0 0 0 {name=xla}
    xschem instance colib/blk.sym 2900 0 0 0 {name=xf schematic=colib/dirb.sch}
    xschem instance colib/blk.sym 3100 0 0 0 {name=xu schematic=colib/noread.sch}
    xschem instance colib/nosuchsch.sym 3300 0 0 0 {name=xm schematic=colib/notes.txt}
    xschem wire 2000 2000 2100 2000
    xschem unselect_all
    set ::said {} ; set ::boxes 0
}
proc sel {nm} { xschem unselect_all ; xschem select instance [idx $nm] }
proc stands {} {
    list [at] [xschem get instances] [xschem get wires] [xschem get modified] \
        [expr {[file exists $::TBB] ? [rbin $::TBB] : {nofile}}] [beside]
}
proc up {} {
    set guard 0
    while {[xschem get currsch] > 0 && [incr guard] < 20} { xschem set_modify 0 ; xschem go_back 0 }
}
proc tabs_down {} {
    catch {xschem new_schematic switch .drw}
    catch {xschem new_schematic destroy_all force}
    catch {xschem new_schematic switch .drw}
}
proc defrow {inst} {
    return [hi_descend_pick_view [hi_descend_enum_views $inst] {} {} [hi_descend_inst_defsch $inst]]
}
set RAW {^hi_descend: cannot descend|^Open in new window: cannot descend}
set ANY {^Descend: |^hi_descend: |^Open in new window: }
set SENTT {^Descend: not going down\. The file of the schematic of block 'xt' \(txt\.sym\) is there and is not a schematic \(it holds no record of a schematic\): /.*/txt\.sch\. Name a schematic in the 'schematic' attribute of 'xt' \(q\), or put a schematic in that file's place, then go down again\. Nothing was opened; the sheet is as it was\.$}
set BRIEFT "Not going down: name a schematic in 'schematic' on 'xt' (q). txt.sch is there and is not a schematic."
set BRIEFD "Not going down: name a schematic in 'schematic' on 'xd' (q). dirb.sch is there and is not a schematic (a folder)."

group T {
    bench ; set before [stands] ; sel xt
    set r [hi_descend_current xt [defrow xt] 1 edit]
    check "T1 the form's OK into a block whose schematic file is a text: refused with its reason, the window on its sheet with its edit, its `*`, its autosave file" \
        [list $r [xschem get descend_error] [expr {[stands] eq $before}]] {0 not-a-schematic 1}
    check "T2 one sentence in the Command window says the file is there and is not a schematic, and what to do; no raw line; no box" \
        [list [said $SENTT] [said $RAW] [said $ANY] $::boxes] {1 0 1 0}
    check "T3 the status line has the short form whole, the way out first" [xschem get statusmsg] $BRIEFT
    bench ; set before [stands] ; sel xt
    set r [xschem descend -fallback]
    check "T4 the toolbar's road: refused, the window as it was, the sentence once on a display, no box" \
        [list $r [xschem get descend_error] [expr {[stands] eq $before}] [said $SENTT] [said $RAW] $::boxes] \
        [list 0 not-a-schematic 1 [expr {$GUI ? 1 : 0}] 0 0]
    bench
    check "T5 the doors that ask a box before they make a tab know the refusal is sure" [descend_sure_refusal xt] 1
    if {!$GUI} {
        puts "skip: T6 T7 T8 need a display (a key pressed in the drawing area; a tab; the box Already open)"
    } else {
        bench ; set before [stands] ; sel xt
        xschem callback .drw 2 400 300 101 0 0 0 ; update idletasks
        check "T6 the editor's own key e: refused, the window as it was, the sentence once, the short form" \
            [list [xschem get descend_error] [expr {[stands] eq $before}] [said $SENTT] $::boxes [xschem get statusmsg]] \
            [list not-a-schematic 1 1 0 $BRIEFT]
        bench ; set before [stands] ; set w0 [llength [xschem windows]] ; sel xt
        set r [by_hand [list hi_descend_newwin xt [defrow xt] tab 1 edit]]
        update idletasks
        set after [stands]
        check "T7 the form's New tab, pressed by a hand: refused, the box Already open is not asked, no tab is left, the bench's level, sheet, devices, wires and `*` as they were, the block selected again, the short form in the window the user is back on" \
            [list $r $::boxes [expr {[llength [xschem windows]] - $w0}] [expr {[lrange $after 0 3] eq [lrange $before 0 3]}] \
                [lindex [xschem selected_set] 0] [said $SENTT] [said $RAW] [xschem get statusmsg]] \
            [list 0 0 0 1 xt 1 0 $BRIEFT]
        tabs_down
        bench ; set w0 [llength [xschem windows]] ; sel xt
        set r [by_hand [list open_sub_schematic]]
        update idletasks
        check "T8 File > Open selected schematic in new window: the same" \
            [list $r $::boxes [expr {[llength [xschem windows]] - $w0}] [said $SENTT] [said $RAW] [xschem get statusmsg]] \
            [list 0 0 0 1 0 $BRIEFT]
        tabs_down
    }
}

group U {
    # the refusal is no step of the undo list: u takes back the edit made before it
    bench ; set w0 [xschem get wires] ; sel xt
    set r [xschem descend -fallback]
    xschem unselect_all
    xschem undo ; set w1 [xschem get wires] ; xschem redo ; set w2 [xschem get wires]
    check "U1 the refusal is no step of the undo list: u takes back the wire drawn before it, U draws it again" \
        [list $r [expr {$w1 - $w0}] [expr {$w2 - $w0}]] {0 -1 0}
}

group L {
    # one level down, inside a block: the same refusal, and the window stays on that block's sheet
    bench ; sel x1
    set r0 [xschem descend -fallback]
    xschem instance colib/txt.sym 700 0 0 0 {name=xt2}
    xschem unselect_all ; set ::said {}
    set before [list [at] [xschem get instances] [xschem get modified]]
    sel xt2
    set r [xschem descend -fallback]
    check "L1 inside a block, one level down: refused the same way, and the window stays on that block's sheet with its edit" \
        [list $r0 $r [xschem get descend_error] [expr {[list [at] [xschem get instances] [xschem get modified]] eq $before}] [lindex $before 0]] \
        {1 0 not-a-schematic 1 {1 blk.sch}}
    up
}

group D {
    bench ; set before [stands] ; sel xd
    set r [hi_descend_current xd [defrow xd] 1 edit]
    check "D1 the schematic file is a folder: refused, the window as it was, the short form says it is a folder, no box" \
        [list $r [xschem get descend_error] [expr {[stands] eq $before}] [xschem get statusmsg] \
            [said {is there and is not a schematic \(it is a folder\): /.*/dirb\.sch\.}] [said $RAW] $::boxes] \
        [list 0 not-a-schematic 1 $BRIEFD 1 0 0]
}

group E {
    foreach {row inst file what} {
        E1 xe empty.sch {an empty file}
        E2 xh hdr.sch {a sheet that holds its header alone}
        E3 xc cmt.sch {a file of comment lines alone}
        E4 xo old.sch {a sheet of an older version, with no header line}
        E5 xy blk.sch {an attribute that names a symbol file (the schematic of that cell is opened)}
        split xsp split.sch {a sheet whose records have their letter on one line and the brace or the numbers on the next}
        late xla late.sch {a sheet that begins after more than 64 KiB of other text}
    } {
        bench ; sel $inst
        set r [xschem descend -fallback]
        check "$row $what goes down as before, and nothing is said" [list $r [at] [said $ANY] $::boxes] [list 1 [list 1 $file] 0 0]
        if {$row eq {E4}} {
            check "E4b ...and the older sheet is read as it was: its wire and its device are there" \
                [list [xschem get wires] [xschem get instances]] {1 1}
        }
        if {$row eq {split}} {
            check "split-b ...and it is read as it was: its wire and its device are there" \
                [list [xschem get wires] [xschem get instances]] {1 1}
        }
        if {$row eq {late}} {
            check "late-b ...and it is read as it was: its wires and its devices are there" \
                [list [xschem get wires] [xschem get instances]] {2 3}
        }
        up
        if {$GUI && $row in {split late}} {
            bench ; set w0 [llength [xschem windows]] ; sel $inst
            set r [by_hand [list hi_descend_newwin $inst [defrow $inst] tab 1 edit]]
            update idletasks
            check "$row-c ...and at the form's New tab: the tab is made on that sheet" \
                [list $r [expr {[llength [xschem windows]] - $w0}] [at]] [list 1 1 [list 1 $file]]
            tabs_down
        }
    }
}

group A {
    set BRIEFN "Not going down: correct or clear 'schematic' on 'xn' (q). It names notes.txt, which is not a schematic."
    bench ; set before [stands] ; sel xn
    set r [hi_descend_current xn [defrow xn] 1 edit]
    check "A1 the file a schematic attribute names is a netlist: refused, the window as it was; the sentence says the attribute names that file and that it can be corrected or cleared" \
        [list $r [xschem get descend_error] [expr {[stands] eq $before}] \
            [said {^Descend: not going down\. The 'schematic' attribute of block 'xn' names colib/notes\.txt, and that file is there and is not a schematic \(it holds no record of a schematic\): /.*/notes\.txt\. Correct the attribute \(q\) so that it names a schematic that can be opened, or clear it to go down into the cell's own schematic \(blk\.sch\), or put a schematic in that file's place, then go down again\. Nothing was opened; the sheet is as it was\.$}] \
            [said $RAW] $::boxes [xschem get statusmsg]] [list 0 not-a-schematic 1 1 0 0 $BRIEFN]
    # the cure `clear it`, followed right after the refusal
    xschem setprop instance [idx xn] schematic
    set ::said {} ; sel xn
    set r [xschem descend -fallback]
    check "A2 the cure `clear it`, followed: the way down goes into the cell's own schematic" [list $r [at]] {1 {1 blk.sch}}
    up
    bench ; set before [stands] ; sel xf
    set r [hi_descend_current xf [defrow xf] 1 edit]
    check "A3 the attribute names a folder: the sentence says the attribute names it; the short form names correcting or clearing it" \
        [list $r [xschem get descend_error] [expr {[stands] eq $before}] \
            [said {^Descend: not going down\. The 'schematic' attribute of block 'xf' names colib/dirb\.sch, and that file is there and is not a schematic \(it is a folder\): /.*/dirb\.sch\. Correct the attribute \(q\) so that it names a schematic that can be opened, or clear it to go down into the cell's own schematic \(blk\.sch\), or put a schematic in that file's place, then go down again\.}] \
            [xschem get statusmsg]] \
        [list 0 not-a-schematic 1 1 "Not going down: correct or clear 'schematic' on 'xf' (q). It names dirb.sch, which is a folder, not a schematic."]
    if {[file readable $NOREAD]} {
        puts "skip: A4 a file of mode 000 can be read here (a privileged user)"
    } else {
        bench ; set before [stands] ; sel xu
        set r [hi_descend_current xu [defrow xu] 1 edit]
        check "A4 the attribute names a file that cannot be read: the sentence says the attribute names it; the ways out are the file's permissions, or the attribute corrected or cleared" \
            [list $r [xschem get descend_error] [expr {[stands] eq $before}] \
                [said {^Descend: not going down\. The 'schematic' attribute of block 'xu' names colib/noread\.sch, and that file is there and cannot be read: /.*/noread\.sch\. Correct the attribute \(q\) so that it names a schematic that can be opened, or clear it to go down into the cell's own schematic \(blk\.sch\), or make that file readable \(its permissions\), then go down again\.}] \
                [xschem get statusmsg]] \
            [list 0 schematic-file-unreadable 1 1 "Not going down: make noread.sch readable, or correct or clear 'schematic' on 'xu' (q). It cannot be read."]
    }
    bench ; set before [stands] ; sel xm
    set r [hi_descend_current xm [defrow xm] 1 edit]
    check "A5 ...and where the cell's own schematic is not there, clearing the attribute is not named" \
        [list $r [xschem get descend_error] [expr {[stands] eq $before}] [said {or clear it}] [xschem get statusmsg]] \
        [list 0 not-a-schematic 1 0 "Not going down: correct 'schematic' on 'xm' (q). It names notes.txt, which is not a schematic."]
}

group S {
    # the editor's test (asked by a way down) and the test of the doors (descend_file_not_a_schematic)
    set table [list \
        {} 0  "  \n\n\t" 0  "# c\n" 0  "# c\n\nv {x}\n" 0  "v {xschem version=1}\n" 0  "G {}\n" 0  "  G{}\r\n" 0 \
        "some words first\nv {xschem version=1}\nN 0 0 10 0 {}\n" 0  "\xEF\xBB\xBFv {xschem version=1}\n" 0 \
        "N 0 0 10 0 {}\n" 0  "N -10 0 10 0 {}" 0  "L 4 0 0 1 1 {}" 0  "T {x} 0 0 0 0 0.2 0.2 {}" 0  "C {a.sym} 0 0 0 0 {}" 0 \
        "This is text" 1  "Notes: x" 1  "A note" 1  "v 20130925 2\n" 1  "* spice\n.subckt a b\n" 1  "#!/bin/sh\necho hi\n" 1 \
        "\x00\x01binary" 1  "\x00\x00\x00" 1  "{}" 1  "N" 0  "v" 0  "v\n" 0  "  K \r\n" 0  "<html>" 1  "C1 a b 1p\nV1 a 0 1\n" 1 \
        "#only\n#comments" 0  "# c\ntext under a comment" 1 \
        "v\n{xschem version=1}\nN\n0 0 10 0 {}\n" 0  "words\nG\n{}\n" 0  "Nb\nvx\n" 1 \
        "[string repeat "* a line of another tool, not a record\n" 2000]v {xschem version=1}\nN 0 0 10 0 {}\n" 0 \
        "[string repeat "just words on a line of a long text\n" 2400]" 1 \
        "[string repeat "# a comment line ......................\n" 2000]N 0 0 10 0 {}\n" 0]
    set bad {}
    bench
    foreach {body exp} $table {
        set f [open $TBL w] ; fconfigure $f -translation binary ; puts -nonewline $f $body ; close $f
        set tcl [descend_file_not_a_schematic $TBL]
        sel xq
        set r [xschem descend -fallback]
        set c [expr {!$r && [xschem get descend_error] eq {not-a-schematic}}]
        up
        if {$tcl != $exp || $c != $exp} { lappend bad [list $body tcl $tcl editor $c exp $exp] }
    }
    check "S1 the editor's test and the doors' test give the expected answer for every content of the table" $bad {}
    file delete -force $TBL
}

group C {
    bench ; sel xt
    set r0 [xschem descend -fallback]
    xschem setprop instance [idx xt] schematic colib/blk2.sch
    set ::said {} ; sel xt
    set r [xschem descend -fallback]
    check "C1 the cure followed right after the refusal (the attribute names a schematic): the way down goes" \
        [list $r0 $r [at]] {0 1 {1 blk2.sch}}
    up
    bench ; sel xt
    set r0 [xschem descend -fallback]
    file copy -force [file join $scratch blk.sch] $TXT
    sel xt
    set r [xschem descend -fallback]
    check "C2 the other cure followed (a schematic is put in that file's place): the way down goes" \
        [list $r0 $r [at]] {0 1 {1 txt.sch}}
    up
    wfile $TXT "This is a note about the block.\nIt is not a schematic."
}

group K {
    bench ; sel xt
    set r [xschem descend]
    check "K1 the scripted verb with no fallback (a script's and the netlister's own walk) is as it was: it is not refused by this issue" \
        [list [xschem get descend_error] [said {is not a schematic}]] {{} 0}
    up
}

rename ciw_echo {}
rename ciw_echo_2010 ciw_echo
foreach b {alert_ tk_messageBox} {
    if {[info commands ${b}_2010] ne {}} { rename $b {} ; rename ${b}_2010 $b }
}
tabs_down
xschem set_modify 0
catch {file attributes $NOREAD -permissions 0644}
foreach f $made { file delete -force $f }
finish
