## test_same_sheet_tab_gets_its_line_2365.tcl -- issue 2365: the tab that `Open selected
## schematic in new window` makes with nothing selected gets its own line in the session log.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_same_sheet_tab_gets_its_line_2365
##
## WHAT THE USER MET. Nothing selected, File > `Open selected schematic in new window` (or the
## key Alt-e, the entry run from the Command palette, the command typed): the question
## `Already open` comes, OK, a second tab shows the sheet, a wire is drawn there. The session
## log held the bare `open_sub_schematic` (the menu, the typed line) or no line at all (the
## palette, the key): given again it asked the question again and stopped where no display
## is, or had one tab and drew the wire into the bench.
##
## Every second xschem here is a fresh one with a HOME of its own, on this suite's display
## (or with none), under `timeout`. The question is answered by a stand-in of the proc that
## raises it, which counts how often it was asked. The fixture is this suite's.
##
## D  each of the four doors, the question answered OK: the lines the log gains, two tabs,
##    the wire typed next in the second; that log given again with a display (the question
##    is not asked, two tabs, the wire in the second) and with none
## C  each door, the question answered Cancel: what the door left before, one tab
## F  a full house; the door with the block selected: as before
## T  a typed line that holds the door beside other work (a wire before it, a wire after it,
##    a `source` whose lines draw a wire and take the door, the door inside `if`, `catch`
##    and a proc): the typed line stays whole and live, and given again the wire it drew is
##    there; the door after `after idle`
## Q  a sheet whose folder's name is data (a space, braces, a `$`, brackets with a command):
##    the tab's line is one command, and given again it makes that tab and runs nothing
## N  (every arm) the tab's line and a wire, written by hand, given again without a display
## H  this suite leaves the test home and the X pointer as it found them
source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
set no_recent_files 1
set ::autosave_backup 0
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set S [test_scratch same_sheet_tab_2365]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
# (A2365_WHY=<a file> in the environment: every second xschem's status, report and the end of
# its output are added to it)
proc why {s} {
  if {![info exists ::env(A2365_WHY)] || $::env(A2365_WHY) eq {}} { return }
  set f [open $::env(A2365_WHY) a] ; puts $f $s ; close $f
}

## THE TEST HOME AND THE X POINTER AS THIS SUITE FOUND THEM. Every second xschem has a home of
## its own inside its own folder, and this suite's own xschem keeps no window places. The
## listing is taken of a TEST home only; the top-level file `lane.display` is a whole
## regression's own (its display lane writes it while a suite runs) and is left out.
set ::home_is_test [expr {[__scratch_home_armed] && [__scratch_env XSCHEM_TEST_HOME] ne {real}}]
proc home_snap {} {
  if {!$::home_is_test} { return {} }
  set home [file normalize $::env(HOME)] ; set o {} ; set todo [list $home]
  while {[llength $todo]} {
    set d [lindex $todo 0] ; set todo [lrange $todo 1 end]
    foreach p [lsort -unique [concat [glob -nocomplain -directory $d *] [glob -nocomplain -directory $d -types hidden *]]] {
      if {[file tail $p] in {. ..} || [string first $::S [file normalize $p]] == 0} continue
      if {$d eq $home && [file tail $p] eq {lane.display}} continue
      set n [string range $p [expr {[string length $home] + 1}] end]
      if {[file type $p] eq {directory}} { lappend todo $p ; lappend o [list $n/ - -] ; continue }
      set h - ; catch { set f [open $p r] ; fconfigure $f -translation binary ; set h [format %08x [zlib crc32 [read $f]]] ; close $f }
      set z - ; catch {set z [file size $p]}
      lappend o [list $n $z $h]
    }
  }
  return [lsort $o]
}
proc home_diff {a b} {
  set o {}
  foreach e $a { set was([lindex $e 0]) $e }
  foreach e $b {
    set n [lindex $e 0]
    if {![info exists was($n)]} { lappend o [list + {*}$e] } elseif {$was($n) ne $e} { lappend o [list ~ {*}$e was {*}[lrange $was($n) 1 2]] }
    unset -nocomplain was($n)
  }
  foreach n [lsort [array names was]] { lappend o [list - $n] }
  return $o
}
proc pointer_at {} { set xy {} ; if {$::GUI} { catch {set xy [winfo pointerxy .]} } ; return $xy }
set ::home0 [home_snap] ; set ::ptr0 [pointer_at]
proc ::store_geom {args} {}

# THE FIXTURE: a bench tbb.sch (a resistor, a block x1 with its schematic, a second
# resistor) and its own library list
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set FX [file join $S fx] ; file mkdir $FX
set SYM "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
append SYM "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
append SYM "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
append SYM "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
append SYM "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
wfile [file join $FX blk.sym] $SYM
wfile [file join $FX blk.sch] "$head\nC {devices/res} 100 0 0 0 {name=R1 value=1k}"
wfile [file join $FX tbb.sch] "$head\nC {devices/res} 200 0 0 0 {name=R1 value=1k}\nC {colib/blk.sym} 500 0 0 0 {name=x1}\nC {devices/res} 500 200 0 0 {name=xr value=1k}"
wfile [file join $FX library.defs] "DEFINE devices [file join $repo xschem_libs_newsym devices]\nDEFINE colib $FX"
proc fxfiles {} { set o {} ; foreach p [lsort [glob -nocomplain -directory $::FX *]] { lappend o [file tail $p] [expr {[file isfile $p] ? [rbin $p] : {not a file}}] } ; return $o }
set FX0 [fxfiles]
set RC [file join $S rc] ; wfile $RC "set no_recent_files 1\nset startup_quiz 0\nset autosave_backup 0"

# A SECOND XSCHEM: `mode` gui (on this suite's display) or nogui (no display at all); `log` 1
# for a session log of its own in <folder>/logdir. Answers {status, report lines}.
set ::children {}
proc child {tag mode log body {from {}}} {
  set dir [file join $::S $tag]
  if {[file exists $dir]} { error "child: the folder of `$tag` is there already" }
  file mkdir $dir ; file mkdir [file join $dir home]
  lappend ::children $tag
  set pre [string map [list @DIR@ $dir @FX@ $::FX @FROM@ $from @RK@ [file join $::here real_keys.py] @S@ $::S] {
set d {@DIR@} ; set fx {@FX@} ; set from {@FROM@} ; set RK {@RK@} ; set S {@S@}
set no_recent_files 1 ; set ::autosave_backup 0 ; set ::tabbed_interface 1
file mkdir [file join $d tmp] ; set ::XSCHEM_TMP_DIR [file join $d tmp]
set ::XSCHEM_LIBRARY_DEFS [file join $fx library.defs] ; set ::library_registry_defs_only 1 ; set ::XSCHEM_LIBRARY_PATH {}
proc rep {s} { set f [open [file join $::d report.txt] a] ; puts $f $s ; close $f }
proc ::store_geom {args} {}
set ::bgerrs {} ; proc bgerror {m} { lappend ::bgerrs [string range [string map [list \n { }] $m] 0 80] }
proc pause {ms} { set ::paused 0 ; after $ms {set ::paused 1} ; vwait ::paused }
proc cut {s} { return [string map [list $::fx/ {<fx>/} $::d/ {<d>/} $::S/ {<s>/}] $s] }
# the question `Already open`, answered by a stand-in that counts how often it is asked
set ::boxes 0 ; set ::answer ok
catch {rename ::already_open_question {}}
proc ::already_open_question {args} { incr ::boxes ; return $::answer }
# the tabs with their sheets, and the wires of each (each tab looked at and the one in front
# put back)
proc tabs {} { set o {} ; catch { foreach {w n} [xschem tab_list] { lappend o [list $w [file tail $n]] } } ; return $o }
proc wires_all {} {
  set o {} ; set old {} ; catch {set old [xschem get current_win_path]}
  catch { foreach {w n} [xschem tab_list] { catch {xschem new_schematic switch $w {} 0} ; lappend o [list $w [xschem get wires]] } }
  catch {xschem new_schematic switch $old {} 0}
  return $o
}
proc leave {} {
  catch { foreach {w n} [xschem tab_list] { catch { xschem new_schematic switch $w ; xschem set_modify 0 } } }
  catch { xschem set_modify 0 }
  exit 0
}
proc log_since {n0} {
  set o {}
  set f [open [xschem get actionlog_filename] r] ; seek $f $n0 ; set new [read $f] ; close $f
  foreach l [split $new \n] { if {[string trim $l] ne {}} { lappend o [cut [string trim $l]] } }
  return $o
}
proc log_size {} { return [file size [xschem get actionlog_filename]] }
proc again {} { set rc [catch {replay_action_log_run $::from} r] ; catch {update} ; return [list $rc $::boxes [tabs] [wires_all]] }
if {[info commands winfo] ne {}} {
  catch {rename ::tk_messageBox ::tk_messageBox_child}
  proc ::tk_messageBox {args} { return ok }
  catch {rename ::ask_save ::ask_save_child}
  proc ::ask_save {args} { return no }
  proc rk_ok {} { return [expr {![catch {exec python3 $::RK $::env(DISPLAY) probe}]}] }
  proc rk {args} { catch {exec python3 $::RK $::env(DISPLAY) run {*}$args} r ; update ; return $r }
  proc ciw_type {cmd} {
    if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update }
    set e .ciw.c.e ; set ::cli_opt_pipe 0
    catch {raise .ciw} ; focus -force $e ; update
    $e delete 1.0 end ; $e insert end $cmd
    set n [llength $::ciw_history]
    event generate $e <KeyPress> -keysym Return ; event generate $e <KeyRelease> -keysym Return ; update
    if {[llength $::ciw_history] == $n} { ciw_exec }
  }
  # the door, by the road `door`: the File menu's entry, the command typed, the entry run from
  # the Command palette, the real key Alt-e after a real click on an empty place of the sheet
  # (the pointer is put back where it stood)
  proc door {door} {
    switch -- $door {
      menu {
        set m .menubar.file ; set idx -1 ; set last [$m index end]
        for {set i 0} {$i <= $last} {incr i} { if {![catch {$m entrycget $i -label} l] && $l eq {Open selected schematic in new window}} { set idx $i } }
        $m invoke $idx
      }
      typed { ciw_type open_sub_schematic }
      palette {
        set id {} ; foreach r $::action_table { if {[dict exists $r label] && [dict get $r label] eq {Open selected schematic in new window}} { set id [dict get $r id] } }
        command_palette . ; update
        set ::palette_query {Open selected schematic in new window} ; palette_refilter
        set at -1 ; set i 0
        foreach r $::palette_rows { if {[dict get $r id] eq $id} { set at $i ; break } ; incr i }
        if {$at < 0} { error "the palette does not list {$id}" }
        .cmd_palette.l selection clear 0 end ; .cmd_palette.l selection set $at ; .cmd_palette.l activate $at
        palette_run
      }
      key {
        lassign [winfo pointerxy .] px py
        catch {raise .} ; update ; pause 200
        rk m:[expr {[winfo rootx .drw] + [winfo width .drw] - 30}],[expr {[winfo rooty .drw] + [winfo height .drw] - 30}] b:1 w:150
        rk k:Alt_L+e w:300
        pause 300
        rk m:$px,$py w:100
      }
    }
    update
  }
  # one session: the door with nothing selected, then a wire typed in the Command window
  proc session {door answer} {
    set ::answer $answer ; set ::boxes 0
    xschem unselect_all ; update
    set n0 [log_size]
    set rc [catch {door $door} e]
    update ; pause 200
    catch {destroy .cmd_palette}
    set l1 [log_since $n0] ; set t1 [tabs]
    ciw_type {xschem wire 0 -1700 100 -1700} ; update
    rep [list s $door $answer $rc [string range $e 0 60] $::boxes $l1 $t1 [wires_all] [xschem get lastsel] $::bgerrs]
  }
  catch {ciw_create} ; update
}
xschem load [file join $fx tbb.sch]
catch {update}
}]
  wfile [file join $dir child.tcl] "$pre\n$body"
  set cmd [list exec env]
  if {$mode eq {nogui}} { lappend cmd -u DISPLAY }
  lappend cmd HOME=[file join $dir home] timeout 150 [info nameofexecutable]
  if {$mode eq {nogui}} { lappend cmd --nogui }
  lappend cmd --pipe -q --norecent --rcfile $::RC
  if {$log} { file mkdir [file join $dir logdir] ; lappend cmd --logdir [file join $dir logdir] } else { lappend cmd --nolog }
  lappend cmd --script [file join $dir child.tcl] >& [file join $dir out.txt] < /dev/null
  set st 0
  if {[catch {uplevel #0 $cmd}]} { set st [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : -1}] }
  set rep {} ; catch {set rep [split [string trim [rbin [file join $dir report.txt]]] \n]}
  why "== $tag ($mode): status $st\n   report: [join $rep "\n           "]\n   output: [string range [string trim [rbin [file join $dir out.txt]]] end-700 end]"
  return [list $st $rep]
}
proc logfile {tag} { return [lindex [glob -nocomplain -directory [file join $::S $tag logdir] *] 0] }
proc line_of {r key} { foreach l [lindex $r 1] { if {[lindex $l 0] eq $key} { return $l } } ; return {} }

set LINE "xschem new_schematic create 1 [file join $FX tbb.sch]"
set LINEC {xschem new_schematic create 1 <fx>/tbb.sch}
set WIRE {xschem wire 0 -1700 100 -1700}
set TWO {{.drw tbb.sch} {.x1.drw tbb.sch}} ; set ONE {{.drw tbb.sch}}
set AGAIN "rep \[list again {*}\[again\]\]\nleave"

## N (every arm): the tab's line and a wire, written by hand, given again without a display
set HANDLOG [file join $S hand.log] ; wfile $HANDLOG "$LINE\n$WIRE"
set r [child n1 nogui 0 $AGAIN $HANDLOG]
check "N1-2365 THE TAB'S LINE GIVEN AGAIN WHERE NO DISPLAY IS (the line and a wire's line, written by hand): two tabs on the sheet, the question is not asked, and the wire is in the second tab ({status; {raised; times the question was asked; the tabs; wires of each}})" \
  [list [lindex $r 0] [lrange [line_of $r again] 1 end]] [list 0 [list 0 0 $TWO {{.drw 0} {.x1.drw 1}}]]

if {!$GUI} {
  puts "skip: D-2365 C-2365 F-2365 the four doors pressed in a second xschem on the display (no display: the menu, the palette and the keys are the display's)"
} elseif {[catch {
  set doors {menu typed palette key}
  set probe [child keys gui 0 "rep \[list keys \[rk_ok\]\]\nleave"]
  if {[lindex [line_of $probe keys] 1] ne {1}} {
    set doors {menu typed palette}
    puts "skip: D-2365-key C-2365-key the key Alt-e (no real keys on this display: python3 with XTEST)"
  }
  # what each door leaves beside the tab's line, as before this issue: the Command window
  # writes what the typed line answered
  set EXTRA {menu {} typed {{#= 1}} palette {} key {}}
  # what each door left before where the question is answered Cancel
  set CANCEL {menu {{# declined: open_sub_schematic}} typed {{# declined: open_sub_schematic} {#= 1}} palette {{# declined: open_sub_schematic}} key {}}
  foreach d $doors {
    set r [child ok_$d gui 1 "session $d ok\nleave"]
    set l [line_of $r s]
    check "D-2365-$d THE DOOR ($d), NOTHING SELECTED, THE QUESTION ANSWERED OK: the log gains the line that makes the tab and no line of the door's own, two tabs show the sheet, and the wire typed next is in the second ({status; raised; times asked; the lines gained; the tabs; wires of each; selected; errors in the background})" \
      [list [lindex $r 0] [lindex $l 3] [lindex $l 5] [lindex $l 6] [lindex $l 7] [lindex $l 8] [lindex $l 9] [lindex $l 10]] \
      [list 0 0 1 [concat [list $LINEC] [dict get $EXTRA $d]] $TWO {{.drw 0} {.x1.drw 1}} 0 {}]
    set g [file join $S again_$d.log] ; wfile $g [rbin [logfile ok_$d]]
    set r [child rd_$d gui 0 $AGAIN $g]
    check "D-2365-$d-again THAT SESSION'S LOG GIVEN AGAIN WITH A DISPLAY: the question is not asked, two tabs show the sheet, the wire is in the second ({status; {raised; times asked; the tabs; wires of each}})" \
      [list [lindex $r 0] [lrange [line_of $r again] 1 end]] [list 0 [list 0 0 $TWO {{.drw 0} {.x1.drw 1}}]]
    set r [child rn_$d nogui 0 $AGAIN $g]
    check "D-2365-$d-nodisplay THE SAME LOG GIVEN AGAIN WHERE NO DISPLAY IS: two tabs, the wire in the second ({status; {raised; times asked; the tabs; wires of each}})" \
      [list [lindex $r 0] [lrange [line_of $r again] 1 end]] [list 0 [list 0 0 $TWO {{.drw 0} {.x1.drw 1}}]]
    set r [child cancel_$d gui 1 "session $d cancel\nleave"]
    set l [line_of $r s]
    check "C-2365-$d THE DOOR ($d), THE QUESTION ANSWERED CANCEL: no tab came, and the door leaves what it left before this issue ({status; raised; times asked; the lines gained; the tabs; wires of each})" \
      [list [lindex $r 0] [lindex $l 3] [lindex $l 5] [lindex $l 6] [lindex $l 7] [lindex $l 8]] \
      [list 0 0 1 [dict get $CANCEL $d] $ONE {{.drw 1}}]
  }
  set g [file join $S again_cancel.log] ; wfile $g [rbin [logfile cancel_menu]]
  set r [child rd_cancel gui 0 $AGAIN $g]
  check "C-2365-again THE LOG OF THE MENU'S SESSION THAT ANSWERED CANCEL, GIVEN AGAIN WITH A DISPLAY: the question is not asked, one tab, the wire in it ({status; {raised; times asked; the tabs; wires of each}})" \
    [list [lindex $r 0] [lrange [line_of $r again] 1 end]] [list 0 [list 0 0 $ONE {{.drw 1}}]]

  ## F: a full house; the block selected
  set r [child full gui 1 "proc ::hi_descend_house_full {} { return 1 }\nsession menu ok\nleave"]
  set l [line_of $r s]
  check "F-2365-1 A FULL HOUSE (every place taken, as the door counts them): the door says its sentence, asks nothing, makes no tab and leaves the comment of a door that did nothing, as before ({status; raised; times asked; the lines gained; the tabs})" \
    [list [lindex $r 0] [lindex $l 3] [lindex $l 5] [lindex $l 6] [lindex $l 7]] [list 0 0 0 {{# declined: open_sub_schematic}} $ONE]
  set r [child blk gui 1 "set ::answer ok ; xschem unselect_all ; xschem select instance x1 ; update\nset n0 \[log_size\]\ndoor menu ; update ; pause 200\nrep \[list b \[log_since \$n0\] \[tabs\] \[xschem get currsch\] \$::boxes\]\nleave"]
  check "F-2365-2 THE DOOR WITH THE BLOCK SELECTED is as before: the line of what it deselected and its own line, a second tab one level down in the block ({status; the lines gained; the tabs; the level; times asked})" \
    [list [lindex $r 0] [lrange [line_of $r b] 1 end]] [list 0 [list {{xschem unselect_all} {open_sub_schematic x1}} {{.drw tbb.sch} {.x1.drw blk.sch}} 1 1]]

  ## T: a typed line that holds the door beside other work
  # the lines a typed line left (the Command window's answer lines `#= ...` left out), the
  # tabs, the wires of each, how often the question was asked
  set TPRE {
proc typed_road {line} {
  set ::answer ok ; set ::boxes 0
  xschem unselect_all ; update
  set n0 [log_size]
  ciw_type $line ; update ; pause 300 ; update
  set o {} ; foreach l [log_since $n0] { if {![string match {#=*} $l]} { lappend o $l } }
  rep [list t $o [tabs] [wires_all] $::boxes $::bgerrs]
}
}
  set TW {xschem wire -400 -1400 -300 -1400}
  set SRC [file join $S src.tcl] ; wfile $SRC "$TW\nopen_sub_schematic"
  # road: {the typed line; the wires of each tab after it in the session; given again where
  # no display is: {raised; the tabs; wires of each}}
  set ROADS [list \
    before [list "$TW ; open_sub_schematic" {{.drw 1} {.x1.drw 0}} [list 0 $ONE {{.drw 1}}]] \
    after  [list "open_sub_schematic ; $TW" {{.drw 0} {.x1.drw 1}} [list 0 $ONE {{.drw 0}}]] \
    source [list "source $SRC"              {{.drw 1} {.x1.drw 0}} [list 0 $ONE {{.drw 1}}]] \
    if     [list "if {1} {open_sub_schematic}" {{.drw 0} {.x1.drw 0}} {}] \
    catch  [list "catch {open_sub_schematic}"  {{.drw 0} {.x1.drw 0}} {}] \
    proc   [list "mydoor"                      {{.drw 0} {.x1.drw 0}} {}]]
  foreach {road spec} $ROADS {
    lassign $spec line wires given
    set r [child t_$road gui 1 "$TPRE\nproc mydoor {} { open_sub_schematic }\ntyped_road [list $line]\nleave"]
    check "T-2365-$road A TYPED LINE THAT HOLDS THE DOOR BESIDE OTHER WORK (`[string map [list $S/ <s>/] $line]`, the question answered OK): the tab comes, the log gains the typed line WHOLE and live and no line of the door's own ({status; the lines gained; the tabs; wires of each; times asked; errors in the background})" \
      [list [lindex $r 0] [lrange [line_of $r t] 1 end]] [list 0 [list [list [string map [list $S/ <s>/] $line]] $TWO $wires 1 {}]]
    if {![llength $given]} continue
    set g [file join $S again_t_$road.log] ; wfile $g [rbin [logfile t_$road]]
    set r [child tn_$road nogui 0 "set r \[again\]\nrep \[list again \[lindex \$r 0\] \[lindex \$r 2\] \[lindex \$r 3\]\]\nleave" $g]
    check "T-2365-$road-again THAT LOG GIVEN AGAIN WHERE NO DISPLAY IS: the typed line is carried out up to the door, where the replay stops with one tab (the door asks nobody there); a wire the session drew before the door is on the sheet, as before this issue ({status; {raised; the tabs; wires of each}})" \
      [list [lindex $r 0] [lrange [line_of $r again] 1 end]] [list 0 $given]
  }
  set r [child t_timer gui 1 "$TPRE\ntyped_road {after idle open_sub_schematic}\nleave"]
  check "T-2365-timer THE DOOR AFTER `after idle`, TYPED: the typed line is written live as before, and the door, pressed by the timer with no wrapper to write it (as a key's press), writes the tab's line too ({status; the lines gained; the tabs; wires of each; times asked; errors in the background})" \
    [list [lindex $r 0] [lrange [line_of $r t] 1 end]] [list 0 [list [list {after idle open_sub_schematic} $LINEC] $TWO {{.drw 0} {.x1.drw 0}} 1 {}]]

  ## Q: the sheet's folder is data
  set ND [file join $S {na me {b} $PWN [set ::PWN 1]}] ; file mkdir $ND
  set NF [file join $ND tbb.sch] ; file copy [file join $FX tbb.sch] $NF
  set NLINE [string map [list $S/ <s>/] [list xschem new_schematic create 1 $NF]]
  set r [child q_name gui 1 "xschem load [list $NF] ; update\nset ::answer ok ; set ::boxes 0 ; xschem unselect_all ; update\nset n0 \[log_size\]\ndoor menu ; update ; pause 200\nset names {} ; foreach {w n} \[xschem tab_list\] { lappend names \[cut \$n\] }\nrep \[list q \[log_since \$n0\] \$names \[info exists ::PWN\] \$::bgerrs\]\nleave"]
  set NNAME [string map [list $S/ <s>/] $NF]
  check "Q-2365-1 THE SHEET'S FOLDER IS DATA (a space, braces, a `\$`, brackets with a command in its name): the tab's line is ONE command that names the file as one word, the second tab shows that file, nothing of the name ran ({status; the lines gained; the tabs' files; the name's command ran; errors in the background})" \
    [list [lindex $r 0] [lrange [line_of $r q] 1 end]] [list 0 [list [list $NLINE] [list $NNAME $NNAME] 0 {}]]
  set g [file join $S again_q.log] ; wfile $g [rbin [logfile q_name]]
  set r [child qn_name nogui 0 "set r \[again\]\nset names {} ; foreach {w n} \[xschem tab_list\] { lappend names \[cut \$n\] }\nrep \[list again \[lindex \$r 0\] \$names \[info exists ::PWN\]\]\nleave" $g]
  check "Q-2365-2 THAT LOG GIVEN AGAIN WHERE NO DISPLAY IS (over the fixture's bench: a script's own load is no line of the log): the second tab shows that file, nothing of the name ran ({status; {raised; the tabs' files; the name's command ran}})" \
    [list [lindex $r 0] [lrange [line_of $r again] 1 end]] [list 0 [list 0 [list <fx>/tbb.sch $NNAME] 0]]
} err]} {
  check "the rows of the display ran to their end" $err {}
}

# nothing of this suite is left behind
set left {}
foreach tag $::children { foreach p [glob -nocomplain -directory [file join $S $tag tmp] *] { lappend left $p } }
foreach p [glob -nocomplain -directory $FX *.autosave* .*.autosave* *~.sch] { lappend left $p }
if {[fxfiles] ne $FX0} { lappend left {the fixture's files are not what this suite wrote} }
check "Z-2365 nothing is left behind: no undo folder of a second xschem, no autosave file beside the fixture's sheets, and the fixture's files are what this suite wrote" $left {}
if {!$::home_is_test} {
  puts "skip: H-2365 the home of this run is a person's own, not a test home (run by hand, or XSCHEM_TEST_HOME=real): it is not walked (tests/headless/run_suites.sh gives the suite a test home)"
} else {
  check "H-2365 THIS SUITE LEAVES THE TEST HOME AND THE X POINTER AS IT FOUND THEM: every file under the home has the name, the size and the hash it had at the suite's start, none is made and none is gone, and the pointer stands where it stood (what differs in the home, by name; the pointer's place)" \
    [list [home_diff $::home0 [home_snap]] [pointer_at]] [list {} $::ptr0]
}

catch { xschem set_modify 0 }
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
} else {
  puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
