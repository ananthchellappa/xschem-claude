## test_autosave_file_not_this_windows_2300.tcl -- issue 2300.
##
## A SESSION DOES NOT REMOVE OR WRITE OVER, UNSEEN, AN AUTOSAVE FILE THAT IT DID NOT WRITE.
##
## Group S (the save): File > Save removed the autosave file beside the saved cell by its NAME,
## whoever wrote it (remove_backup() in save_schematic(), src/save.c): with the autosave off an
## earlier session's newer file went at the save, nothing kept, nothing said. Now the save asks
## the question the first edit asks (backup_aside_due()), keeps such a file aside first
## (backup_keep_aside(): <cell>_unsaved_<date>_<time>.<ext>) and says so; where no copy can be
## made the file is LEFT and one sentence says so (save_backup_done(); autosave_left_say,
## src/xschem.tcl). Every other file goes at the save as before.
##
## Group T (two xschem on one sheet): "this window's own" was decided by the file's NAME after
## the first edit, so another session's unsaved work was written over at this window's next
## edit. Now the file is this window's only while it still is the one noted after its own last
## write (backup_is_as_noted()); one that is not is kept aside first, at every edit that
## finds one.
##
## Where no copy can be made the file is left, and nothing of this window touches it until it
## is moved away or removed: the next save leaves it again and the next edit's autosave write
## is refused, as at a first edit where no copy can be made (issue 2291). And the BYTES decide
## whether a file under this window's name is this window's own: its own file with another
## time or another inode is not kept aside. The same for the file of a level the window went
## down from (level_backup_as_noted()): touched while the window was in the block, it is taken
## at the way up with nothing said and nothing kept; with other bytes it is said and kept.
##
## The rows read the files from the disk, by their bytes. Nothing of the tree is written.
## Every bench is made new in a folder of its own under the suite's scratch folder
## (test_scratch), which goes as a whole when the suite ends. The suite deletes nothing; it
## renames inside that scratch folder only, through `inside_scratch_rename`, which refuses
## any other path.
##
## Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R14-U-fix.md.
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

set ::autosave_backup 1
set no_recent_files 1
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch autosave_not_mine_2300]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
proc wbin {p t} { set f [open $p w]; fconfigure $f -translation binary; puts -nonewline $f $t; close $f }

# THE FIXTURE: tb (V1, R1, four labels) in a folder of its own for every row group. The earlier
# session's file is the bench without V1; another one, of other bytes, without l1 too.
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set TBTEXT "$head
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -30 0 0 {name=l1 lab=IN}
C {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}
C {devices/res} 200 0 0 0 {name=R1 value=1k}
C {devices/lab_pin} 200 -30 0 0 {name=l3 lab=IN}
C {devices/lab_pin} 200 30 0 0 {name=l4 lab=0}\n"
regsub {\nC \{devices/vsource\}[^\n]*} $TBTEXT {} EARLIER
regsub {\nC \{devices/lab_pin\} 0 -30[^\n]*} $EARLIER {} EARLIER2
# a library of the scratch folder with a block (two pins, R1, R2) and its symbol: for the save
# of a symbol and for an edit one level down
set HIER [file join $scratch lib]
file mkdir $HIER
set t "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
append t "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
append t "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
append t "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
append t "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
set SYMTEXT $t
set BLKTEXT "$head
C {devices/iopin} 100 -100 0 0 {name=p1 lab=A}
C {devices/iopin} 100 100 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R1 value=1k}
C {devices/res} 300 0 0 0 {name=R2 value=2k}\n"
set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE colib $HIER"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set ::netlist_dir [file join $scratch sim]
file mkdir $::netlist_dir

proc idx {nm} {
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} {
        if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
    }
    return -1
}
proc has {nm} { expr {[idx $nm] >= 0} }
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc upd {} { if {$::GUI} { update } }
proc one_window {} {
    foreach w [xschem windows] {
        set p [lindex $w 0]
        if {$p eq {.drw}} continue
        catch {xschem new_schematic switch $p {} 0}
        catch {xschem set_modify 0}
        catch {xschem new_schematic destroy $p {} 0}
    }
    catch {xschem new_schematic switch .drw {} 0}
}
# a bench made new in the folder $tag of the scratch folder and loaded as a script loads it
# (nothing is asked): ::D the folder, ::TB the bench, ::TBB its autosave file's name
proc bench {tag} {
    one_window
    xschem set_modify 0
    xschem clear force
    set ::D [file join $::scratch $tag]
    file mkdir $::D
    set ::TB [file join $::D tb.sch] ; set ::TBB [file join $::D tb~.sch]
    # the bench's file is older than anything this run writes beside it, as a saved cell is; its
    # time is set ONCE, before the load (a time that moves after the load marks the sheet changed)
    set ::T_CELL [expr {[clock seconds] - 100}]
    wbin $::TB $::TBTEXT ; file mtime $::TB $::T_CELL
    set ::autosave_backup 1
    xschem load $::TB ; xschem unselect_all
    set ::BOXES {}
    unset -nocomplain ::autosave_aside_said ::autosave_left_said ::autosave_failed_said
}
# the file an earlier session left: $bytes, $age seconds newer than the bench's file
proc earlier {{bytes {}} {age 50}} {
    if {$bytes eq {}} { set bytes $::EARLIER }
    wbin $::TBB $bytes
    file mtime $::TBB [expr {$::T_CELL + $age}]
    return [file mtime $::TBB]
}
# what another session does to the autosave file while this window has the sheet: its bytes
# are put into the file in place (as an xschem writes a file that is not its own), $later
# seconds after the file's time as it stands
proc other_session_writes {bytes {later 0}} {
    set t [file mtime $::TBB]
    set f [open $::TBB r+] ; fconfigure $f -translation binary ; chan truncate $f 0
    puts -nonewline $f $bytes ; close $f
    if {$later} { file mtime $::TBB [expr {$t + $later}] }
}
# the name a file kept aside must have: the cell, `_unsaved_`, the autosave file's own date and time
proc aside_name {cell ext mt {n {}}} { return "${cell}_unsaved_[clock format $mt -format %Y%m%d_%H%M%S]$n$ext" }
proc kept {{cell tb}} { return [lsort [glob -nocomplain -tails -directory $::D ${cell}_unsaved_*]] }
# how many kept files hold exactly these bytes
proc kept_with {bytes} {
    set n 0
    foreach k [kept] { if {[rbin [file join $::D $k]] eq $bytes} { incr n } }
    return $n
}
proc bakhas {nm} { if {![file exists $::TBB]} { return nofile } ; return [regexp "name=$nm\\M" [rbin $::TBB]] }
proc cellhas {nm} { return [regexp "name=$nm\\M" [rbin $::TB]] }
proc said {} { if {[info exists ::autosave_aside_said]} { return $::autosave_aside_said } ; return {} }
proc left {} { if {[info exists ::autosave_left_said]} { return $::autosave_left_said } ; return {} }
proc failed {} { if {[info exists ::autosave_failed_said]} { return $::autosave_failed_said } ; return {} }
proc forget {} { unset -nocomplain ::autosave_aside_said ::autosave_left_said ::autosave_failed_said }
proc status_line {} { set t {} ; catch {set t [.statusbar.1 cget -text]} ; return $t }
# the one rename this suite makes: both names inside the suite's scratch folder, or nothing
proc inside_scratch_rename {from to} {
    set root [file normalize $::scratch]
    if {$root eq {} || $root eq {/}} { error "inside_scratch_rename: no scratch folder" }
    foreach p [list $from $to] {
        if {[string first "$root/" [file normalize $p]] != 0} { error "inside_scratch_rename: refused, outside the scratch folder: $p" }
    }
    file rename -force -- $from $to
}
# the names a kept copy of the autosave file (its time $mt) would take, all taken by other files
proc take_kept_names {mt} {
    set base [file rootname [aside_name tb .sch $mt]]
    wbin [file join $::D $base.sch] "other bytes 1\n"
    for {set i 2} {$i < 100} {incr i} { wbin [file join $::D ${base}_$i.sch] "other bytes $i\n" }
}
proc ahead {} { set a ? ; catch {set a [xschem get backup_ahead]} ; return $a }

# no box of the product holds a row: the title is recorded, the answer is $::ANSWER
set ::BOXES {} ; set ::ANSWER cancel
if {[llength [info commands ::tk_messageBox]]} { rename ::tk_messageBox ::u_real_box }
proc ::tk_messageBox {args} {
    set t {} ; catch {set t [dict get $args -title]}
    lappend ::BOXES $t
    return $::ANSWER
}

group {S, the save} {
    # ---- the autosave off, an earlier session's newer file never asked about, an edit, File > Save ----
    bench s1
    set mt [earlier]
    set want [aside_name tb .sch $mt]
    set ::autosave_backup 0
    del R1
    set stays [expr {[rbin $::TBB] eq $::EARLIER}]
    xschem save
    set s [said]
    check "U2300-S1 THE AUTOSAVE OFF, AN EARLIER SESSION'S NEWER FILE THAT WAS NEVER ASKED ABOUT, Delete R1 (the\
           file as it was), File > Save: the file's bytes are kept first, under the kept name with the earlier\
           file's own time; then the autosave file is removed and the cell holds the edit" \
        [list $stays [kept] [kept_with $::EARLIER] [file exists $::TBB] [cellhas R1] [cellhas V1]] \
        [list 1 [list $want] 1 0 0 1]
    check "U2300-S2 the save says ONE sentence: what it removed, whose work that was, and where it is kept, with\
           the kept file's whole path" \
        [list [regexp {this save removed the autosave file tb~\.sch} $s] [regexp {never asked about} $s] \
              [expr {[string first "kept first, as [file join $::D $want]" $s] >= 0}] [left] [failed]] {1 1 1 {} {}}
    puts "note: the sentence as the product says it: $s"
    if {$GUI} {
        update
        # the old claim of this row: `... kept as <file> (File > Open)`. File > Open on an edited
        # sheet asks `save file?` first; the short form names the door that asks nothing
        check "U2300-S2d on a display the status line holds the short form with the kept file's name and the door\
               that opens it beside the sheet" \
            [status_line] "Earlier unsaved work kept as $want (File > Open in new window)"
    } else { puts "skip: U2300-S2d the status line (this arm has no display)" }
    check "U2300-S2w the sentence sends the user to File > Open in new window (which asks nothing on an edited\
           sheet and opens the file beside it), not to File > Open" \
        [list [regexp {to see it, File > Open in new window and choose that file} $s] [regexp {File > Open that file} $s]] {1 0}
    forget
    xschem save
    check "U2300-S3 a second save right after: nothing more is kept and nothing is said" \
        [list [kept] [said] [left]] [list [list $want] {} {}]
    set ::autosave_backup 1

    # ---- the files a save removes as before ----
    bench s4
    earlier
    xschem backup answered
    set ::autosave_backup 0
    del R1
    xschem save
    set ::autosave_backup 1
    check "U2300-S4 A FILE THE QUESTION WAS ANSWERED ABOUT (`xschem backup answered`, as Cancel in the box notes\
           it) goes at the save as before: removed, nothing kept, nothing said" \
        [list [file exists $::TBB] [kept] [said] [left]] {0 {} {} {}}
    bench s5
    earlier {} -50
    set ::autosave_backup 0
    del R1
    xschem save
    set ::autosave_backup 1
    check "U2300-S5 a file OLDER than the cell (never offered, issue 1959) goes at the save as before: removed,\
           nothing kept, nothing said" \
        [list [file exists $::TBB] [kept] [said] [left]] {0 {} {} {}}
    bench s6
    del R1
    set mine [bakhas V1]
    xschem save
    check "U2300-S6 THIS WINDOW'S OWN FILE (the autosave on, Delete R1, File > Save) goes at the save as before:\
           removed, nothing kept, nothing said" \
        [list $mine [file exists $::TBB] [kept] [said] [left]] {1 0 {} {} {}}

    # ---- no copy can be made: the file is left ----
    bench s7
    set mt [earlier]
    set base [file rootname [aside_name tb .sch $mt]]
    wbin [file join $::D $base.sch] "other bytes 1\n"
    for {set i 2} {$i < 100} {incr i} { wbin [file join $::D ${base}_$i.sch] "other bytes $i\n" }
    set ::autosave_backup 0
    del R1
    xschem save
    set l [left]
    # the old claim of this row's last three figures: the sentence said `move tb~.sch away now`,
    # because the next edit wrote over the file and the next save removed it ({... 1 {} {}}).
    # Now the file stays, and the sentence says so
    check "U2300-S7 NO COPY CAN BE MADE (the kept name and its _2 to _99 all taken by other files), the autosave\
           off, an edit, File > Save: the earlier file is LEFT as it is, no hundredth file is made, the cell\
           holds the edit, and one sentence says so with the cause and what holds from here on: no autosave\
           file of this sheet until that file is moved away or removed (no `now`, nothing takes the file)" \
        [list [expr {[file exists $::TBB] && [rbin $::TBB] eq $::EARLIER}] [llength [kept]] [cellhas R1] \
              [regexp {so this save left it as it is} $l] [regexp {all taken} $l] \
              [regexp {keeps no autosave file of this sheet until that file is moved away or removed} $l] \
              [regexp {away now|writes over it|next save removes} $l] [said] [failed]] {1 99 0 1 1 1 0 {} {}}
    puts "note: the sentence as the product says it: $l"
    forget
    set ::autosave_backup 1
    del l4
    set f [failed]
    # the old claim of this row: "the next edit that is autosaved writes over the file left (this
    # window's sheet: V1, no R1), nothing more is kept" ({1 0 99 {}}). Now nothing of this window
    # touches the file left: the edit's autosave write is refused, as at a first edit where no
    # copy can be made (issue 2291)
    check "U2300-S8 AFTER THE SAVE THAT LEFT THE FILE, THE NEXT EDIT WITH THE AUTOSAVE ON: the file still holds the\
           earlier bytes, nothing more is kept, the edit is not autosaved (the sheet is ahead of its file), and\
           the refusal of an edit whose copy cannot be made says so with the cause" \
        [list [expr {[file exists $::TBB] && [rbin $::TBB] eq $::EARLIER}] [llength [kept]] [ahead] \
              [regexp {no copy of it could be made} $f] [regexp {all taken} $f] \
              [regexp {this edit and the later ones are not autosaved} $f] [said] [left]] {1 99 1 1 1 1 {} {}}
    puts "note: the sentence as the product says it: $f"
    if {$GUI} {
        update
        check "U2300-S8d on a display the status line holds the refusal's short form, as at a first edit whose copy\
               cannot be made" \
            [status_line] {Autosave file not written: it holds earlier unsaved work. Move it away to keep that.}
    } else { puts "skip: U2300-S8d the status line (this arm has no display)" }
    forget
    del l3
    xschem save
    set second [list [left] [said]]
    forget
    del l2
    check "U2300-S13 TWO SAVES AND THREE AUTOSAVED EDITS LATER the file left is still there with the earlier bytes:\
           the second save leaves it again and says nothing more (said once for a file and a cause), the cell\
           holds the edits, no hundredth file was made" \
        [list [expr {[file exists $::TBB] && [rbin $::TBB] eq $::EARLIER}] [llength [kept]] $second \
              [cellhas R1] [cellhas l4] [cellhas l3] [cellhas V1] [said]] {1 99 {{} {}} 0 0 0 1 {}}
    # ---- the file is moved away: the next edit is autosaved as ever ----
    inside_scratch_rename $::TBB [file join $::D moved_away.sch]
    forget
    del l1
    check "U2300-S14 THE FILE IS MOVED AWAY (by the user): the next edit writes this window's autosave file as\
           ever (V1, no l1), nothing is kept, nothing is said, and the moved file holds the earlier bytes" \
        [list [bakhas V1] [bakhas l1] [llength [kept]] [said] [failed] [left] \
              [expr {[rbin [file join $::D moved_away.sch]] eq $::EARLIER}] [ahead]] {1 0 99 {} {} {} 1 0}
    xschem set_modify 0

    # ---- Save as onto a cell beside which an earlier session's file stands ----
    bench s9
    set other [file join $::D other.sch] ; set otherb [file join $::D other~.sch]
    wbin $other $::TBTEXT ; file mtime $other $::T_CELL
    wbin $otherb $::EARLIER2 ; file mtime $otherb [expr {$::T_CELL + 50}]
    set want [aside_name other .sch [file mtime $otherb]]
    del R1
    set ::ANSWER yes
    catch {xschem saveas $other schematic}
    set ::ANSWER cancel
    set k [lsort [glob -nocomplain -tails -directory $::D other_unsaved_*]]
    check "U2300-S9 SAVE AS ONTO ANOTHER CELL beside which an earlier session's newer file stands: that file is\
           kept aside under the other cell's name before the save removes it, and the sentence says so" \
        [list [file tail [xschem get schname]] $k [expr {[llength $k] == 1 && [rbin [file join $::D [lindex $k 0]]] eq $::EARLIER2}] \
              [file exists $otherb] [regexp {this save removed the autosave file other~\.sch} [said]]] \
        [list other.sch [list $want] 1 0 1]
    xschem set_modify 0
}
group {S, a symbol} {
    # ---- the save of a symbol: the same rule, the kept file keeps the symbol's extension ----
    one_window
    xschem set_modify 0 ; xschem clear force
    forget
    set SD [file join $::scratch sym1] ; file mkdir $SD
    set sym [file join $SD cell.sym] ; set symb [file join $SD cell~.sym]
    wbin $sym "$::SYMTEXT\n" ; file mtime $sym [expr {[clock seconds] - 100}]
    xschem load $sym ; xschem unselect_all
    set theirs "$::SYMTEXT\nL 4 -30 -30 30 -30 {}\n"
    wbin $symb $theirs ; file mtime $symb [expr {[clock seconds] - 50}]
    set want "cell_unsaved_[clock format [file mtime $symb] -format %Y%m%d_%H%M%S].sym"
    set ::autosave_backup 0
    xschem set_modify 1
    xschem save
    set ::autosave_backup 1
    set k [lsort [glob -nocomplain -tails -directory $SD cell_unsaved_*]]
    check "U2300-S12 THE SAVE OF A SYMBOL (cell.sym, an earlier session's cell~.sym never asked about, the autosave\
           off, the sheet marked changed, File > Save): the earlier file is kept aside as a .sym file, then\
           removed, and the save says so" \
        [list $k [expr {[llength $k] == 1 && [rbin [file join $SD [lindex $k 0]]] eq $theirs}] [file exists $symb] \
              [regexp {this save removed the autosave file cell~\.sym} [said]]] [list [list $want] 1 0 1]
    xschem set_modify 0
}
group {S, a folder that takes no new file} {
    bench s10
    earlier
    set ::autosave_backup 0
    del R1
    file attributes $::D -permissions 0555
    set can [catch {close [open [file join $::D probe_new] w]}]
    if {$can} {
        set rcs [catch {xschem save}]
        set l [left]
        # the old claim of this row's last figure: `copy tb~.sch into another folder now`
        check "U2300-S10 A FOLDER THAT TAKES NO NEW FILE, the autosave off, an edit, File > Save (the cell is written\
               in place): the earlier file is left as it is and the sentence names the folder and a copy into\
               another folder" \
            [list $rcs [expr {[file exists $::TBB] && [rbin $::TBB] eq $::EARLIER}] [kept] [cellhas R1] \
                  [regexp {so this save left it as it is} $l] [regexp {takes no new file} $l] \
                  [regexp {copy tb~\.sch into another folder \(it cannot be moved away} $l] \
                  [regexp {away now|writes over it|next save removes} $l]] {0 1 {} 0 1 1 1 0}
        forget
        set ::autosave_backup 1
        del l4
        set f [failed]
        set e1 [expr {[rbin $::TBB] eq $::EARLIER}]
        forget
        xschem save
        del l3
        file attributes $::D -permissions 0755
        check "U2300-S15 IN THAT FOLDER, THE NEXT EDIT WITH THE AUTOSAVE ON, A SECOND SAVE AND ONE MORE EDIT: the file\
               left holds the earlier bytes after each, the edit's refusal names the folder, and nothing is kept" \
            [list $e1 [regexp {takes no new file} $f] [regexp {not autosaved} $f] \
                  [expr {[file exists $::TBB] && [rbin $::TBB] eq $::EARLIER}] [kept] [cellhas l4]] {1 1 1 1 {} 0}
    } else {
        file attributes $::D -permissions 0755
        puts "skip: U2300-S10 U2300-S15 a folder that takes no new file (this user can write into a folder of mode 555)"
    }
    set ::autosave_backup 1
    xschem set_modify 0
}
group {S, a file that cannot be read} {
    bench s16
    earlier
    file attributes $::TBB -permissions 0000
    if {[catch {rbin $::TBB}]} {
        set ::autosave_backup 0
        del R1
        xschem save
        set l [left]
        set there1 [file exists $::TBB]
        forget
        del l4
        xschem save
        set there2 [file exists $::TBB]
        set ::autosave_backup 1
        del l3
        set there3 [file exists $::TBB]
        file attributes $::TBB -permissions 0644
        check "U2300-S16 AN EARLIER FILE THAT CANNOT BE READ (mode 000), the autosave off, an edit, File > Save, an\
               edit, a second save, then an edit with the autosave on: the file is there after each with the\
               earlier bytes, nothing is kept, and the save's sentence names the cause and no clause about what\
               takes the file" \
            [list $there1 $there2 $there3 [expr {[rbin $::TBB] eq $::EARLIER}] [kept] [regexp {cannot be read} $l] \
                  [regexp {away now|writes over it|next save removes} $l]] {1 1 1 1 {} 1 0}
    } else {
        file attributes $::TBB -permissions 0644
        puts "skip: U2300-S16 a file that cannot be read (this user reads a file of mode 000)"
    }
    xschem set_modify 0
}
group {S, the bytes of the cell} {
    # ---- a file that holds the very bytes the save writes into the cell is never kept ----
    bench s19
    set ::autosave_backup 0
    del R1
    xschem save
    set saved [rbin $::TB]
    wbin $::TBB $saved
    file mtime $::TBB [expr {[file mtime $::TB] + 50}]
    forget
    xschem set_modify 1
    xschem save
    check "U2300-S19 A FILE NEWER THAN THE CELL, NEVER ASKED ABOUT, THAT HOLDS THE VERY BYTES THE SAVE WRITES INTO THE\
           CELL: nothing is kept (that work is in the cell), the file goes, nothing is said" \
        [list [expr {[rbin $::TB] eq $saved}] [file exists $::TBB] [kept] [said] [left]] {1 0 {} {} {}}
    set ::autosave_backup 1

    # ---- the other roads of a save ----
    bench s20
    set other [file join $::D other.sch] ; set otherb [file join $::D other~.sch]
    wbin $other $::TBTEXT ; file mtime $other $::T_CELL
    wbin $otherb $::EARLIER2 ; file mtime $otherb [expr {$::T_CELL + 50}]
    set want [aside_name other .sch [file mtime $otherb]]
    del R1
    set own [bakhas V1]
    set ::ANSWER yes
    catch {xschem saveas $other schematic}
    set ::ANSWER cancel
    set k [lsort [glob -nocomplain -tails -directory $::D *_unsaved_*]]
    set after [list [file exists $::TBB] [file exists $otherb]]
    forget
    del l1
    check "U2300-S20 SAVE AS ONTO ANOTHER CELL WITH THE AUTOSAVE ON (this window's own tb~.sch is there too): the\
           other cell's earlier file is kept aside under that cell's name, this window's own file goes with\
           nothing kept, and the next edit writes other~.sch and keeps nothing" \
        [list $own $k [expr {[llength $k] == 1 && [rbin [file join $::D [lindex $k 0]]] eq $::EARLIER2}] $after \
              [file exists $otherb] [llength [glob -nocomplain -directory $::D *_unsaved_*]] [said]] \
        [list 1 [list $want] 1 {0 0} 1 1 {}]
    xschem set_modify 0
    bench s21
    set mt [earlier]
    set ::autosave_backup 0
    del R1
    xschem save fast
    set ::autosave_backup 1
    check "U2300-S21 `xschem save fast` (the cell view dialog's save) after an edit: the earlier file is kept aside,\
           then removed, and the save says so" \
        [list [kept] [kept_with $::EARLIER] [file exists $::TBB] [regexp {this save removed the autosave file tb~\.sch} [said]]] \
        [list [list [aside_name tb .sch $mt]] 1 0 1]
    xschem set_modify 0
    bench s22
    earlier
    xschem backup answered
    del R1
    set wrote [list [bakhas V1] [bakhas R1] [kept] [said]]
    xschem save
    check "U2300-S22 A FILE THE QUESTION WAS ANSWERED ABOUT (as Cancel notes it), THEN AN EDIT WITH THE AUTOSAVE ON,\
           THEN A SAVE: the edit writes over the file as the box said it would, the save removes this window's\
           file, nothing is kept and nothing is said at either" \
        [list $wrote [file exists $::TBB] [kept] [said] [left]] {{1 0 {} {}} 0 {} {} {}}
}
group {S, a save that ends the session} {
    # ---- Quit answered Yes: the save's sentence is on the terminal, with a display as without ----
    bench s23
    set mt [earlier]
    xschem set_modify 0 ; xschem clear force
    set pr  [file join $::D child.tcl]
    set rc  [file join $::D child_rc]
    set err [file join $::D child.err]
    wfile $rc "set XSCHEM_LIBRARY_DEFS {$::XSCHEM_LIBRARY_DEFS}\nset library_registry_defs_only 1\nset XSCHEM_LIBRARY_PATH {}\nset no_recent_files 1\nset autosave_backup 0\nset startup_quiz 0"
    wfile $pr [string map [list @TB@ $::TB] {
xschem load {@TB@}
set n [xschem get instances]
for {set i 0} {$i < $n} {incr i} { if {![catch {xschem getprop instance $i name} g] && $g eq {R1}} { xschem select instance $i } }
xschem delete
proc ::ask_save {args} { return yes }
after 60000 { puts stderr {the child did not end at its Quit} ; exit 7 }
quit_xschem
}]
    set arm [expr {$GUI ? {} : {--nogui}}]
    set rc_child [catch {exec timeout 100 [info nameofexecutable] {*}$arm --pipe -q --nolog --rcfile $rc --script $pr 2> $err} out]
    set errtext {} ; catch {set errtext [rbin $err]}
    set want [aside_name tb .sch $mt]
    check "U2300-S23 File > `Quit Xschem` ANSWERED Yes IN A SESSION OF ITS OWN (a child; on the display arm it has the\
           display): the earlier work is kept aside, the cell holds the edit, and the save's sentence, with the\
           kept file's whole path, is on the session's standard error exactly once" \
        [list [kept] [kept_with $::EARLIER] [file exists $::TBB] [cellhas R1] \
              [regexp -all {this save removed the autosave file tb~\.sch} $errtext] \
              [expr {[string first "kept first, as [file join $::D $want]" $errtext] >= 0}]] [list [list $want] 1 0 0 1 1]
    if {[regexp -all {this save removed} $errtext] != 1} { puts "note: the child (display=$GUI): exec $rc_child [string range $out 0 200]; its standard error: [string range $errtext 0 500]" }
}
group {S, the session log} {
    set LOG {} ; catch {set LOG [xschem get actionlog_filename]}
    if {$LOG ne {} && [file exists $LOG]} {
        bench s24
        earlier
        set ::autosave_backup 0
        del R1
        set n0 [llength [split [rbin $LOG] \n]]
        xschem save
        set ::autosave_backup 1
        set added [lrange [split [rbin $LOG] \n] [expr {$n0 - 1}] end]
        set notes 0 ; set live 0
        foreach l $added {
            if {[regexp {^# 'tb\.sch': this save removed the autosave file tb~\.sch} $l]} { incr notes }
            if {[regexp {this save removed} $l] && ![regexp {^#} $l]} { incr live }
        }
        check "U2300-S24 WITH A SESSION LOG the save's sentence is in the log once, as a comment (no line of it is\
               a command)" [list $notes $live] {1 0}
    } else {
        puts "skip: U2300-S24 the save's sentence in the session log (no session log on this run: it runs with --logdir)"
    }
}
group {S, no display} {
    bench s11
    set mt [earlier]
    xschem set_modify 0 ; xschem clear force
    set pr  [file join $::D child.tcl]
    set rc  [file join $::D child_rc]
    set err [file join $::D child.err]
    wfile $rc "set XSCHEM_LIBRARY_DEFS {$::XSCHEM_LIBRARY_DEFS}\nset library_registry_defs_only 1\nset XSCHEM_LIBRARY_PATH {}\nset no_recent_files 1\nset autosave_backup 0"
    wfile $pr [string map [list @TB@ $::TB] {
xschem load {@TB@}
set n [xschem get instances]
for {set i 0} {$i < $n} {incr i} { if {![catch {xschem getprop instance $i name} g] && $g eq {R1}} { xschem select instance $i } }
xschem delete
xschem save
}]
    set rc_child [catch {exec timeout 100 [info nameofexecutable] --nogui --pipe -q --nolog --rcfile $rc --script $pr 2> $err} out]
    set errtext {} ; catch {set errtext [rbin $err]}
    set want [aside_name tb .sch $mt]
    check "U2300-S11 A SESSION WITH NO DISPLAY (a child, --nogui, the autosave off) that saves: the file is kept\
           all the same, the autosave file is gone, and the sentence, with the kept file's whole path, is on\
           its standard error" \
        [list [kept] [kept_with $::EARLIER] [file exists $::TBB] \
              [expr {[string first "kept first, as [file join $::D $want]" $errtext] >= 0}] \
              [regexp {this save removed} $errtext]] [list [list $want] 1 0 1 1]
    if {[string first "kept first" $errtext] < 0} { puts "note: the child's standard error: [string range $errtext 0 400] (exec: $rc_child [string range $out 0 200])" }
}

group {T, two xschem on one sheet} {
    # ---- another session's bytes in the file this window wrote ----
    bench t1
    del R1
    set own [list [bakhas V1] [bakhas R1]]
    other_session_writes $::EARLIER2
    set mt [file mtime $::TBB]
    del l2
    set s [said]
    check "U2300-T1 THIS WINDOW WROTE THE AUTOSAVE FILE (Delete R1), ANOTHER SESSION'S BYTES ARE PUT INTO IT, then\
           this window's next edit: those bytes are kept aside first, the file holds this window's sheet, and\
           the edit's sentence says where they are" \
        [list $own [kept] [kept_with $::EARLIER2] [bakhas V1] [bakhas R1] [bakhas l2] \
              [regexp {this edit replaced the autosave file tb~\.sch} $s] [failed]] \
        [list {1 0} [list [aside_name tb .sch $mt]] 1 1 0 0 1 {}]
    forget
    del l3
    xschem undo
    xschem redo
    check "U2300-T2 the edits after it, an undo and a redo: the file is this window's own again, nothing more is\
           kept and nothing is said" \
        [list [llength [kept]] [said] [failed] [bakhas l3]] {1 {} {} 0}
    xschem set_modify 0

    # ---- bytes of the same LENGTH, written at another time ----
    bench t3
    del R1
    set mine [rbin $::TBB]
    regsub {name=V1 value=1} $mine {name=V1 value=7} theirs
    other_session_writes $theirs 3
    del l2
    check "U2300-T3 another session's sheet of the SAME LENGTH, written three seconds later: kept aside all the\
           same (the file is known by what it is: size and time of writing among them)" \
        [list [expr {[string length $mine] == [string length $theirs]}] [llength [kept]] [kept_with $theirs] \
              [regexp {value=7} [rbin $::TBB]]] {1 1 1 0}
    xschem set_modify 0

    # ---- this window's own file is never kept ----
    bench t4
    del R1 ; del l4 ; del l3
    xschem undo
    check "U2300-T4 THIS SESSION'S OWN FILE (three edits and an undo, no other session): nothing kept, nothing said" \
        [list [bakhas R1] [kept] [said] [failed]] {0 {} {} {}}
    xschem set_modify 0

    # ---- a save after another session wrote the file ----
    bench t5
    del R1
    other_session_writes $::EARLIER2
    set mt [file mtime $::TBB]
    xschem save
    check "U2300-T5 this window edited (its own file), another session wrote the file, then File > Save here: the\
           other session's bytes are kept aside before the save removes the file, and the save says so" \
        [list [kept] [kept_with $::EARLIER2] [file exists $::TBB] [regexp {this save removed} [said]]] \
        [list [list [aside_name tb .sch $mt]] 1 0 1]

    # ---- no copy can be made of the other session's file: it is left, the edit not autosaved ----
    bench t6
    del R1
    other_session_writes $::EARLIER2
    set mt [file mtime $::TBB]
    set base [file rootname [aside_name tb .sch $mt]]
    wbin [file join $::D $base.sch] "other bytes 1\n"
    for {set i 2} {$i < 100} {incr i} { wbin [file join $::D ${base}_$i.sch] "other bytes $i\n" }
    del l2
    set s [failed]
    check "U2300-T6 the other session's file and NO COPY CAN BE MADE (the names all taken): the file is left as\
           it is, this edit is not autosaved, and the refusal says so with the cause" \
        [list [expr {[rbin $::TBB] eq $::EARLIER2}] [llength [kept]] [regexp {no copy of it could be made} $s] \
              [regexp {all taken} $s] [regexp {the save removes} $s] [said]] {1 99 1 1 0 {}}
    puts "note: the sentence as the product says it: $s"
    xschem set_modify 0
}
group {T, this window's own file with another time} {
    # ---- the bytes decide: a touch, a restore, and what is NOT this window's ----
    bench t11
    del R1
    set mine [rbin $::TBB]
    file mtime $::TBB [expr {[file mtime $::TBB] + 5}]
    del l1
    set first [list [kept] [said] [failed] [bakhas V1] [bakhas l1]]
    forget
    del l2
    set second [list [kept] [said]]
    xschem save
    check "U2300-T11 ONE SESSION, ITS OWN AUTOSAVE FILE GIVEN ANOTHER TIME BY ANOTHER PROGRAM (five seconds later),\
           then an edit, one more edit and File > Save: the file's bytes are this window's own, so nothing is\
           kept and nothing is said at any of the three; the file holds each edit and goes at the save" \
        [list $first $second [kept] [said] [left] [file exists $::TBB]] {{{} {} {} 1 0} {{} {}} {} {} {} 0}
    bench t12
    del R1
    file mtime $::TBB [expr {[file mtime $::TBB] + 5}] ; del l1 ; set a [llength [kept]]
    file mtime $::TBB [expr {[file mtime $::TBB] + 5}] ; del l2 ; set b [llength [kept]]
    file mtime $::TBB [expr {[file mtime $::TBB] + 5}] ; xschem undo ; set c [llength [kept]]
    check "U2300-T12 the own file touched before EACH of three edits (the third an undo): no kept file after any,\
           nothing said" [list $a $b $c [said] [failed]] {0 0 0 {} {}}
    xschem set_modify 0
    bench t13
    del R1
    file mtime $::TBB [expr {[file mtime $::TBB] + 5}]
    xschem save
    check "U2300-T13 the own file touched, then File > Save: nothing is kept (it would be the saved sheet itself),\
           nothing is said, the file goes" [list [kept] [said] [left] [file exists $::TBB] [cellhas R1]] {{} {} {} 0 0}
    bench t14
    del R1
    set mine [rbin $::TBB]
    file stat $::TBB st0
    wbin [file join $::D restored.tmp] $mine
    inside_scratch_rename [file join $::D restored.tmp] $::TBB
    file stat $::TBB st1
    del l1
    check "U2300-T14 the own file put back by another program as a NEW FILE with the same bytes (another inode, as\
           a restore or a tool that copies a folder does it), then an edit: nothing is kept, nothing is said" \
        [list [expr {$st0(ino) != $st1(ino)}] [kept] [said] [failed] [bakhas l1]] {1 {} {} {} 0}
    xschem set_modify 0
    # ---- what stays kept: another session's bytes, however alike the file looks ----
    bench t15
    del R1
    set mine [rbin $::TBB]
    set t0 [file mtime $::TBB]
    regsub {name=V1 value=1} $mine {name=V1 value=7} theirs
    other_session_writes $theirs
    file mtime $::TBB $t0
    del l2
    check "U2300-T15 ANOTHER SESSION'S SHEET OF THE SAME SIZE, THE FILE'S TIME PUT BACK TO THE SAME SECOND: its bytes\
           are not this window's, so it is kept aside" \
        [list [expr {[string length $mine] == [string length $theirs]}] [llength [kept]] [kept_with $theirs] \
              [regexp {value=7} [rbin $::TBB]]] {1 1 1 0}
    xschem set_modify 0
    bench t16
    del R1
    file stat $::TBB st0
    other_session_writes $::EARLIER2
    file mtime $::TBB [expr {$::T_CELL - 500}]
    set want [aside_name tb .sch [file mtime $::TBB]]
    del l1
    file stat $::TBB st1
    check "U2300-T16 ANOTHER SESSION'S BYTES UNDER THIS WINDOW'S NAME WITH A TIME OLDER THAN THE CELL: kept aside\
           whatever its time (under that old time's name), and this window's sheet is then written into the\
           same file in place" \
        [list [kept] [kept_with $::EARLIER2] [expr {$st0(ino) == $st1(ino)}] [bakhas V1] [bakhas l1]] [list [list $want] 1 1 1 0]
    xschem set_modify 0
}
group {T, one level down} {
    # ---- the block's own autosave file, one level down ----
    one_window
    xschem set_modify 0 ; xschem clear force
    forget
    set ::D $::HIER
    set top [file join $::HIER top.sch] ; set blk [file join $::HIER blk.sch]
    wbin [file join $::HIER blk.sym] $::SYMTEXT
    wbin $top "$::head\nC {devices/res} 200 0 0 0 {name=R1 value=1k}\nC {colib/blk.sym} 500 0 0 0 {name=x1}\n"
    wbin $blk $::BLKTEXT
    file mtime $top [expr {[clock seconds] - 100}] ; file mtime $blk [expr {[clock seconds] - 100}]
    set ::descend_readonly 0
    xschem load $top ; xschem unselect_all
    xschem select instance [idx x1] ; xschem descend
    set lvl [xschem get currsch]
    set ::TBB [file join $::HIER blk~.sch]
    del R2
    set own [bakhas R2]
    regsub {name=p1 lab=A} $::BLKTEXT {name=p1 lab=Z} theirs
    other_session_writes $theirs
    del R1
    set k [kept blk]
    check "U2300-T9 ONE LEVEL DOWN (the way down by hand, Delete R2 in the block, another session's bytes put into\
           the block's autosave file, Delete R1): those bytes are kept aside beside the block, the file holds\
           this window's block, and nothing is kept beside the bench" \
        [list $lvl $own [llength $k] [expr {[llength $k] == 1 && [rbin [file join $::HIER [lindex $k 0]]] eq $theirs}] \
              [bakhas R1] [bakhas R2] [kept top] [regexp {this edit replaced the autosave file blk~\.sch} [said]]] \
        {1 0 1 1 0 0 {} 1}
    # ---- the way up answered Yes: that save keeps the other session's file aside too ----
    regsub {name=p2 lab=B} $::BLKTEXT {name=p2 lab=Y} theirs2
    other_session_writes $theirs2
    forget
    if {[llength [info procs ::ask_save]]} { rename ::ask_save ::u_real_ask_save }
    proc ::ask_save {args} { return yes }
    xschem go_back
    rename ::ask_save {}
    if {[llength [info procs ::u_real_ask_save]]} { rename ::u_real_ask_save ::ask_save }
    set k [kept blk]
    set n 0 ; foreach f $k { if {[rbin [file join $::HIER $f]] eq $theirs2} { incr n } }
    check "U2300-T10 THE WAY UP ANSWERED Yes (the block is saved by that door) after another session wrote the\
           block's autosave file once more: its bytes are kept aside before the save removes the file, the\
           block's file holds this window's block, and the window is on the bench" \
        [list [xschem get currsch] [llength $k] $n [file exists $::TBB] [regexp {name=R1\M} [rbin $blk]] \
              [regexp {this save removed the autosave file blk~\.sch} [said]]] {0 2 1 0 0 1}
    xschem set_modify 0
}
group {T, a level the window went down from} {
    # ---- the autosave file of a level above: the bytes decide there as for the sheet on screen ----
    # a bench (R1, R3, the block x1) in a folder of its own; the block (R1, R2, the block x2) and
    # the leaf in the library folder, written new for every row
    proc levels_bench {tag} {
        one_window
        xschem set_modify 0 ; xschem clear force
        forget
        set ::D [file join $::scratch $tag]
        file mkdir $::D
        set ::TOP [file join $::D top2.sch] ; set ::TOPB [file join $::D top2~.sch]
        set ::MID [file join $::HIER mid.sch] ; set ::MIDB [file join $::HIER mid~.sch]
        wbin [file join $::HIER mid.sym] $::SYMTEXT ; wbin [file join $::HIER leaf.sym] $::SYMTEXT
        wbin $::TOP "$::head\nC {devices/res} 200 0 0 0 {name=R1 value=1k}\nC {devices/res} 400 0 0 0 {name=R3 value=1k}\nC {colib/mid.sym} 500 0 0 0 {name=x1}\n"
        wbin $::MID "${::BLKTEXT}C {colib/leaf.sym} 500 0 0 0 {name=x2}\n"
        wbin [file join $::HIER leaf.sch] $::BLKTEXT
        foreach f [list $::TOP $::MID [file join $::HIER leaf.sch]] { file mtime $f [expr {[clock seconds] - 100}] }
        set ::descend_readonly 0 ; set ::autosave_backup 1
        xschem load $::TOP ; xschem unselect_all
    }
    proc way_up {} {
        unset -nocomplain ::way_up_file ::way_up_file_brief
        xschem go_back
        return [list [xschem get currsch] [xschem get modified] [expr {[info exists ::way_up_file] ? $::way_up_file : {}}] [ahead]]
    }
    proc mid_kept {} { return [llength [glob -nocomplain -directory $::HIER mid_unsaved_*]] }

    levels_bench lv1
    del R1
    xschem select instance [idx x1] ; xschem descend
    set lvl [xschem get currsch]
    file mtime $::TOPB [expr {[file mtime $::TOPB] + 7}]
    set up [way_up]
    set there [list [has R1] [has R3]]
    forget
    del R3
    check "U2300-T17 THE FILE OF A LEVEL ABOVE GOT ANOTHER TIME WHILE THE WINDOW WAS ONE LEVEL DOWN (Delete R1 on the\
           bench, the way down, the bench's autosave file touched, the way up, Delete R3): the bench comes back\
           with its edit and nothing is said at the way up; the next edit keeps nothing aside and says nothing,\
           and the file holds the bench as it is now" \
        [list $lvl $up $there [kept top2] [said] [regexp {name=R1\M} [rbin $::TOPB]] [regexp {name=R3\M} [rbin $::TOPB]]] \
        {1 {0 1 {} 0} {0 1} {} {} 0 0}
    xschem set_modify 0

    levels_bench lv2
    del R1
    xschem select instance [idx x1] ; xschem descend
    del R2
    xschem select instance [idx x2] ; xschem descend
    set lvl [xschem get currsch]
    file mtime $::TOPB [expr {[file mtime $::TOPB] + 7}]
    file mtime $::MIDB [expr {[file mtime $::MIDB] + 7}]
    set up1 [way_up]
    set there1 [list [has R1] [has R2]]
    forget
    del R1
    set mid1 [list [mid_kept] [said]]
    if {[llength [info procs ::ask_save]]} { rename ::ask_save ::u_real_ask_save }
    proc ::ask_save {args} { return yes }
    set up0 [way_up]
    rename ::ask_save {}
    if {[llength [info procs ::u_real_ask_save]]} { rename ::u_real_ask_save ::ask_save }
    set there0 [list [has R1] [has R3] [said]]
    forget
    del R3
    check "U2300-T18 TWO LEVELS DOWN, THE FILES OF BOTH LEVELS ABOVE TOUCHED (Delete R1 on the bench, down, Delete R2\
           in the block, down again, both autosave files touched): the way up to the block is silent and shows\
           its edit, an edit there keeps nothing aside; the way up to the bench (the block saved by that door)\
           is silent and shows its edit, and an edit there keeps nothing aside and says nothing" \
        [list $lvl $up1 $there1 $mid1 $up0 $there0 [kept top2] [mid_kept] [said]] \
        {2 {1 1 {} 0} {1 0} {0 {}} {0 1 {} 0} {0 1 {}} {} 0 {}}
    xschem set_modify 0

    levels_bench lv3
    del R1
    xschem select instance [idx x1] ; xschem descend
    set own [rbin $::TOPB]
    regsub {name=R3 value=1k} $own {name=R3 value=9k} theirs
    set ::TBB $::TOPB
    other_session_writes $theirs 7
    set up [way_up]
    set brief {} ; catch {set brief $::way_up_file_brief}
    set there [list [has R1] [has R3]]
    forget
    del R3
    set k [kept top2]
    set n 0 ; foreach f $k { if {[rbin [file join $::D $f]] eq $theirs} { incr n } }
    check "U2300-T19 OTHER BYTES IN THE FILE OF A LEVEL ABOVE (one byte changed, the same size, while the window was\
           one level down): the way up says that the file is not this window's (this tab's, where the\
           window shows tabs) and shows the window's own bench; the next edit keeps those other bytes aside\
           and says so" \
        [list $up [regexp {shows this (window|tab)'s own edits; its autosave file is not this (window|tab)'s} $brief] $there \
              [llength $k] $n [regexp {this edit replaced the autosave file top2~\.sch} [said]]] \
        {{0 1 kept 1} 1 {0 1} 1 1 1}
    xschem set_modify 0

    if {$GUI} {
        levels_bench lv4
        del R1
        xschem select instance [idx x1] ; xschem descend
        file mtime $::TOPB [expr {[file mtime $::TOPB] + 7}]
        set ::BOXES {} ; set ::ANSWER ok
        set rc [catch {xschem ask_unsaved} e]
        set ::ANSWER cancel
        check "U2300-T20 A DISCARD FROM INSIDE THE BLOCK AFTER THE BENCH'S FILE GOT ANOTHER TIME (Delete R1 on the bench,\
               the way down, the bench's autosave file touched, the question about unsaved data answered OK):\
               the file is removed as the window's own" \
            [list $rc $e [llength $::BOXES] [file exists $::TOPB]] {0 1 1 0}
        xschem set_modify 0
        catch {xschem go_back}
        xschem set_modify 0
    } else {
        puts "skip: U2300-T20 a discard from inside the block after a touch of the bench's file (its question needs a display)"
    }

    levels_bench lv5
    del R1
    xschem select instance [idx x1] ; xschem descend
    set own [rbin $::TOPB]
    file stat $::TOPB st0
    set tmp [file join $::D top2_same_bytes.tmp]
    wbin $tmp $own
    inside_scratch_rename $tmp $::TOPB
    file stat $::TOPB st1
    set up [way_up]
    set there [list [has R1] [has R3]]
    forget
    del R3
    check "U2300-T21 THE FILE OF A LEVEL ABOVE REPLACED BY A NEW FILE WITH THE SAME BYTES (another inode) while the window\
           was one level down: the way up is silent and shows the bench with its edit, the next edit keeps\
           nothing aside and says nothing" \
        [list [expr {$st0(ino) != $st1(ino)}] $up $there [kept top2] [said]] {1 {0 1 {} 0} {0 1} {} {}}
    xschem set_modify 0
}
group {S, the way down from the edited sheet} {
    # ---- after a save that left the file the window is in the state of a first edit whose copy
    #      cannot be made: the way down by hand from the edited sheet behaves the same in both ----
    proc way_down_state {cell saved_first} {
        one_window
        xschem set_modify 0 ; xschem clear force
        forget
        set top [file join $::HIER $cell.sch] ; set bak [file join $::HIER $cell~.sch]
        wbin [file join $::HIER blk.sym] $::SYMTEXT
        wbin [file join $::HIER blk.sch] $::BLKTEXT
        wbin $top "$::head\nC {devices/res} 200 0 0 0 {name=R1 value=1k}\nC {devices/res} 400 0 0 0 {name=R3 value=1k}\nC {colib/blk.sym} 500 0 0 0 {name=x1}\n"
        set t0 [expr {[clock seconds] - 100}]
        file mtime $top $t0 ; file mtime [file join $::HIER blk.sch] $t0
        set earlier "$::head\nC {colib/blk.sym} 500 0 0 0 {name=x1}\n"
        wbin $bak $earlier ; file mtime $bak [expr {$t0 + 50}]
        set base "${cell}_unsaved_[clock format [file mtime $bak] -format %Y%m%d_%H%M%S]"
        wbin [file join $::HIER $base.sch] "other bytes 1\n"
        for {set i 2} {$i < 100} {incr i} { wbin [file join $::HIER ${base}_$i.sch] "other bytes $i\n" }
        set ::descend_readonly 0
        set ::autosave_backup [expr {!$saved_first}]
        xschem load $top ; xschem unselect_all
        del R1
        if {$saved_first} { xschem save ; set ::autosave_backup 1 ; forget ; del R3 }
        set refusal [regexp {no copy of it could be made} [failed]]
        set ::BOXES {} ; set ::ASKS 0
        xschem select instance [idx x1]
        set rc [catch {xschem descend} r]
        set lvl [xschem get currsch]
        set out [list $refusal [ahead] $rc $r $lvl $::ASKS [llength $::BOXES] [expr {[rbin $bak] eq $earlier}] \
                      [llength [glob -nocomplain -directory $::HIER ${cell}_unsaved_*]]]
        set guard 0
        while {[xschem get currsch] > 0 && [incr guard] < 5} { xschem set_modify 0 ; xschem go_back 2 }
        xschem set_modify 0
        return $out
    }
    if {[llength [info procs ::ask_save]]} { rename ::ask_save ::u_real_ask_save2 }
    proc ::ask_save {args} { incr ::ASKS ; return {} }
    set a [way_down_state down_a 0]
    set b [way_down_state down_b 1]
    rename ::ask_save {}
    if {[llength [info procs ::u_real_ask_save2]]} { rename ::u_real_ask_save2 ::ask_save }
    set ::autosave_backup 1
    check "U2300-S17 THE WAY DOWN BY HAND FROM THE EDITED SHEET, in the state of a first edit whose copy cannot be\
           made and in the state after a save that left the file and one more edit: the same in both (the\
           refusal said, the sheet ahead of its file, what the way down answers, the level, what was asked),\
           and in both the earlier file holds its bytes and no hundredth file is made" \
        [list [expr {$a eq $b}] [lindex $b 0] [lindex $b 1] [lindex $b 7] [lindex $b 8]] {1 1 1 1 99}
    puts "note: the way down in that state (refusal said, ahead, rc, answer, level, questions, boxes, bytes kept, kept names): first edit: $a ; after a save: $b"
}
group {T, a real second xschem} {
    # ---- by turns: this window, a second xschem (a child with no display), this window ----
    bench t7
    del R1
    set a0 [list [bakhas R1] [bakhas l1]]
    set pr [file join $::D child.tcl] ; set rc [file join $::D child_rc] ; set err [file join $::D child.err]
    wfile $rc "set XSCHEM_LIBRARY_DEFS {$::XSCHEM_LIBRARY_DEFS}\nset library_registry_defs_only 1\nset XSCHEM_LIBRARY_PATH {}\nset no_recent_files 1\nset autosave_backup 1"
    wfile $pr [string map [list @TB@ $::TB] {
xschem load {@TB@}
set n [xschem get instances]
for {set i 0} {$i < $n} {incr i} { if {![catch {xschem getprop instance $i name} g] && $g eq {l1}} { xschem select instance $i } }
xschem delete
exit
}]
    set rcc [catch {exec timeout 100 [info nameofexecutable] --nogui --pipe -q --nolog --rcfile $rc --script $pr 2> $err} out]
    set b1 [list [bakhas R1] [bakhas l1]]
    set k1 [llength [kept]]
    set theirs [rbin $::TBB]
    forget
    del l2
    check "U2300-T7 A REAL SECOND XSCHEM on the same sheet (a child: it deletes l1 and ends unsaved; it kept THIS\
           window's file aside first, issue 2291), then this window's next edit: the second session's work\
           (a sheet with R1 and without l1) is kept aside, one file and one sentence for the turn" \
        [list $a0 $b1 $k1 [llength [kept]] [kept_with $theirs] [regexp {R1\M} $theirs] \
              [regexp {this edit replaced the autosave file tb~\.sch} [said]] [bakhas R1] [bakhas l2]] \
        [list {0 1} {1 0} 1 2 1 1 1 0 0]
    if {$k1 != 1} {
        set errtext {} ; catch {set errtext [rbin $err]}
        puts "note: the child: exec $rcc [string range $out 0 200]; its standard error: [string range $errtext 0 400]"
    }
    xschem set_modify 0
}
group {T, two tabs of one session} {
    # ---- two tabs of THIS session on one sheet write one file in turn: nothing is kept ----
    set tabs0 0 ; catch {set tabs0 $::tabbed_interface}
    set ::tabbed_interface 1
    if {$GUI} { catch {setup_tabbed_interface} ; update }
    if {[llength [info commands ::already_open_question]]} { rename ::already_open_question ::u_already_open_question }
    proc ::already_open_question {args} { return ok }
    bench t8
    set w1 [xschem get current_win_path]
    del R1
    xschem new_schematic create noconfirm $::TB ; upd
    set w2 [xschem get current_win_path]
    del l4
    xschem new_schematic switch $w1 ; upd
    set back [xschem get current_win_path]
    del l3
    check "U2300-T8 TWO TABS OF THIS SESSION on one sheet edit in turn (tab 1, tab 2, tab 1): the file is this\
           session's whichever tab wrote it last: nothing is kept, nothing is said" \
        [list [expr {$w1 ne $w2}] [expr {$back eq $w1}] [kept] [said] [failed]] {1 1 {} {} {}}
    one_window
    xschem set_modify 0
    set ::tabbed_interface $tabs0
    if {$GUI} { catch {setup_tabbed_interface} ; update }
}
group {S, the file a save left, for another tab and the next session} {
    # ---- the file a save left stays work not yet asked about, for every window and session ----
    # the bench in a folder that takes no new file for the length of one save with the autosave
    # off: 1 when that save left the earlier file there (0 where the folder takes a file anyway)
    proc left_bench {tag} {
        bench $tag
        earlier
        set ::autosave_backup 0
        del R1
        file attributes $::D -permissions 0555
        set can [catch {close [open [file join $::D probe_new] w]}]
        if {$can} { xschem save }
        set ::autosave_backup 1
        set l [left]
        forget
        return [expr {$can && $l ne {} && [file exists $::TBB] && [rbin $::TBB] eq $::EARLIER}]
    }
    set tabs0 0 ; catch {set tabs0 $::tabbed_interface}
    set ::tabbed_interface 1
    if {$GUI} { catch {setup_tabbed_interface} ; update }
    proc ::already_open_question {args} { return ok }

    if {[left_bench s25]} {
        set newer [expr {[file mtime $::TBB] > [file mtime $::TB]}]
        set w1 [xschem get current_win_path]
        set ::BOXES {}
        xschem new_schematic create noconfirm $::TB ; upd
        set w2 [xschem get current_win_path]
        set asked [expr {[lsearch -exact $::BOXES {Recover unsaved changes?}] >= 0}]
        forget
        if {!$asked} { del l4 }
        set f [failed]
        set held [expr {[file exists $::TBB] && [rbin $::TBB] eq $::EARLIER}]
        file attributes $::D -permissions 0755
        check "U2300-S25 A SECOND TAB OF THIS SESSION ON THE SHEET AFTER A SAVE THAT LEFT THE FILE (a folder that takes no\
               new file): the file is newer than the saved cell; the tab is asked about it at its door where\
               that door asks, and where it is not asked its first edit does not write over the file: the file\
               holds the earlier bytes, nothing is kept, and the edit's autosave is refused with the sentence" \
            [list [expr {$w1 ne $w2}] $newer $held [kept] \
                  [expr {$asked || [regexp {holds unsaved work this window was never asked about} $f]}]] {1 1 1 {} 1}
        puts "note: U2300-S25 on this arm: asked at the tab's door=$asked; the refusal: [string range $f 0 150]"
    } else {
        file attributes $::D -permissions 0755
        puts "skip: U2300-S25 a second tab after a save that left the file (this folder takes a new file whatever its mode)"
    }
    one_window
    xschem set_modify 0

    if {[left_bench s26]} {
        set ::BOXES {} ; set ::ANSWER cancel
        set r [xschem_recover_backup $::TB]
        file attributes $::D -permissions 0755
        check "U2300-S26 THE QUESTION THAT A START AND AN OPEN ASK (xschem_recover_backup) AFTER A SAVE THAT LEFT THE FILE:\
               the file is newer than the saved cell, so it is asked about (answered Cancel here: nothing is\
               loaded and the file holds the earlier bytes)" \
            [list $::BOXES $r [expr {[file exists $::TBB] && [rbin $::TBB] eq $::EARLIER}] [xschem get modified]] \
            [list [list {Recover unsaved changes?}] 0 1 0]
    } else {
        file attributes $::D -permissions 0755
        puts "skip: U2300-S26 the question after a save that left the file (this folder takes a new file whatever its mode)"
    }
    xschem set_modify 0

    if {[left_bench s27]} {
        file attributes $::D -permissions 0755
        set pr  [file join $::D next.tcl]
        set rc  [file join $::D next_rc]
        wfile $rc "set XSCHEM_LIBRARY_DEFS {$::XSCHEM_LIBRARY_DEFS}\nset library_registry_defs_only 1\nset XSCHEM_LIBRARY_PATH {}\nset no_recent_files 1\nset autosave_backup 1\nset startup_quiz 0"
        wfile $pr [string map [list @TB@ $::TB] {
xschem load {@TB@}
set n [xschem get instances]
for {set i 0} {$i < $n} {incr i} { if {![catch {xschem getprop instance $i name} g] && $g eq {l4}} { xschem select instance $i } }
xschem delete
exit 0
}]
        set rc_child [catch {exec timeout 100 [info nameofexecutable] --nogui --pipe -q --nolog --rcfile $rc --script $pr 2> [file join $::D next.err]} out]
        check "U2300-S27 THE NEXT SESSION ON THE SHEET AFTER A SAVE THAT LEFT THE FILE (the folder takes files again; a\
               session of its own loads the sheet and makes one edit with the autosave on): the earlier work is\
               not written over: it is in one kept file, whole" \
            [list [kept_with $::EARLIER] [llength [kept]]] {1 1}
        if {[kept_with $::EARLIER] != 1} { puts "note: U2300-S27 the session of its own: exec $rc_child [string range $out 0 200]" }
    } else {
        file attributes $::D -permissions 0755
        puts "skip: U2300-S27 the next session after a save that left the file (this folder takes a new file whatever its mode)"
    }
    xschem set_modify 0
    one_window
    set ::tabbed_interface $tabs0
    if {$GUI} { catch {setup_tabbed_interface} ; update }
}
group {S, Yes at the question about a file that cannot be read} {
    # ---- Yes about an autosave file that cannot be read loads nothing and leaves the file ----
    # the alert of a load that fails is recorded, not shown (on a display it is a window that
    # may wait to be closed)
    if {[llength [info procs ::alert_]]} { rename ::alert_ ::u_real_alert }
    proc ::alert_ {args} { lappend ::BOXES alert ; return 1 }
    bench s28
    earlier
    file attributes $::TBB -permissions 0000
    if {[catch {rbin $::TBB}]} {
        # a save that leaves the file (it cannot be copied) gives it the save's time: asked about
        set ::autosave_backup 0
        del R1
        xschem save
        set ::autosave_backup 1
        set saved [rbin $::TB]
        set n0 [xschem get instances]
        set newer [expr {[file mtime $::TBB] > [file mtime $::TB]}]
        forget ; unset -nocomplain ::backup_offer_unread_said
        # how many times the sentence is said: every write of its variable is counted
        set ::U_SAID 0
        proc ::u_said_once {args} { incr ::U_SAID }
        trace add variable ::backup_offer_unread_said write ::u_said_once
        set ::BOXES {} ; set ::ANSWER yes
        set r [xschem_recover_backup $::TB]
        set ::ANSWER cancel
        trace remove variable ::backup_offer_unread_said write ::u_said_once
        set u {} ; catch {set u $::backup_offer_unread_said}
        check "U2300-S28 Yes AT `Recover unsaved changes?` ABOUT AN AUTOSAVE FILE THAT CANNOT BE READ (mode 000; a save\
               left it and gave it the save's time): the question is asked and nothing else is put up, nothing is\
               loaded (the answer is 0), the sheet holds the cell's own devices and is not marked unsaved, the\
               file is there, and one sentence, said once, says that it cannot be read and is left as it is" \
            [list $newer $::BOXES $r [expr {[xschem get instances] == $n0}] [has V1] [xschem get modified] \
                  [file exists $::TBB] [regexp {cannot be read.*left as it is} $u] $::U_SAID] \
            [list 1 [list {Recover unsaved changes?}] 0 1 1 0 1 1 1]
        forget
        catch {xschem save}
        set cell_same [expr {[rbin $::TB] eq $saved}]
        set there [file exists $::TBB]
        catch {file attributes $::TBB -permissions 0644}
        check "U2300-S29 ...THEN File > Save's COMMAND: the cell on the disk is the cell as it was saved before the\
               question, the autosave file is still there with the earlier bytes, and nothing was kept aside" \
            [list $cell_same $there [expr {[file exists $::TBB] && [rbin $::TBB] eq $::EARLIER}] [kept]] {1 1 1 {}}
        set ::BOXES {} ; set ::ANSWER yes
        set r [xschem_recover_backup $::TB]
        set ::ANSWER cancel
        check "U2300-S30 ...THEN THE FILE IS MADE READABLE AND THE QUESTION IS ASKED AGAIN, AS THE SENTENCE SAYS, Yes: the\
               earlier work is the sheet (R1 is back, V1 is not there), marked unsaved" \
            [list $::BOXES $r [has R1] [has V1] [xschem get modified]] [list [list {Recover unsaved changes?}] 1 1 0 1]
    } else {
        catch {file attributes $::TBB -permissions 0644}
        puts "skip: U2300-S28 U2300-S29 U2300-S30 Yes about a file that cannot be read (this user reads a file of mode 000)"
    }
    catch {file attributes $::TBB -permissions 0644}
    rename ::alert_ {}
    if {[llength [info procs ::u_real_alert]]} { rename ::u_real_alert ::alert_ }
    set ::autosave_backup 1
    xschem set_modify 0
}

# nothing is left behind: the benches are in the scratch folder, which goes with the suite
catch {one_window}
catch {xschem set_modify 0}
catch {xschem clear force}
if {$fail} {
    puts "RESULT: $fail check(s) FAILED ($npass passed)"
} else {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
}
flush stdout
exit [expr {$fail ? 1 : 0}]
