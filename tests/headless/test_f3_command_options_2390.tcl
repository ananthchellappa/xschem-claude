# test_f3_command_options_2390.tcl -- issue 2390: F3 brings up the options form of the drawing
# command that is active (wire, line, rectangle, arc, circle, polygon).
#
# Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_f3_command_options_2390
#
# What a designer asked for (doc/claude/issues/2390-*.md): a command starts with no form, on
# its options as they stand; F3 while it is active brings up a form (thick, dashed, the fill,
# the wire's corner style); what is set applies from the next piece or shape on, is kept for
# the session, and the form comes down when the command ends.
#
# Rows (the suite's letter F and the issue's number):
#   F2390-A*  the engine's name of the command that is active (`xschem get command_active`),
#             in every state of a wire, a line and each shape, of a move and of a copy. Every arm.
#   F2390-O*  an option read and set (`command_option`), what is refused and what the refusal
#             says, and the attribute string the engine is given (`command_options_prop`).
#             Every arm.
#   F2390-S*  each command, with the stock settings and with the user's: one object drawn, the
#             option set, a second drawn, the option taken off, a third drawn. The first and the
#             third are plain, the second carries the attribute, read from the SAVED sheet;
#             one undo step per object. The stock keys that begin a wire and a rectangle at
#             the pointer. Every arm.
#   F2390-C*  the corner style: `xschem set manhattan_lines`, what the next wire is. Every arm.
#   F2390-M*  a device moved with its wires where its feed is two pieces in one line (a plain
#             and a thick one): no wire is left that is neither horizontal nor vertical, the
#             pin stays on its net, the next move is made, the trace says what the pass that
#             makes the exit stub did; a pin whose normal lies; a true corner keeps its stub,
#             and a wire slanted as drawn at the far end is taken along as it always was.
#             Every arm.
#   F2390-B*  a rectangle drawn on the pin layer of a symbol takes no option. Every arm.
#   F2390-D*  the form: not up at the command's start, up at F3, its title and what it shows,
#             down at Escape, at another command and at the shape put down, up between two
#             wires, Close, where it stands and its buttons at a small height (a display).
#   F2390-R*  remembered: the command started again shows and uses the last options; a fresh
#             xschem starts plain (a child). Every arm (the form's part: a display).
#   F2390-N*  F3 with nothing active and in a move: one sentence, the sheet and the selection
#             as they were. Every arm.
#   F2390-P*  F3 with Add Wire Label, Add Pin or Create Instance up: that form in front,
#             nothing placed, what was typed kept (a display).
#   F2390-W*  two windows and two tabs: each F3 serves the window it was typed in; the
#             window closed, its form is down (a display).
#   F2390-L*  the session log (--logdir): the line of an option set by the form, the lines of
#             the objects, no line of a form that only came and went; the log given again in
#             a fresh xschem draws the same objects with the same attributes.
#   F2390-K*  REAL keys and a real pointer (a display that is an Xvfb of this machine, with
#             XTEST): F3, a real click on the tick, then drawing with no click on the sheet
#             between; the key that cycles the corner moves the form; a run of pieces with the
#             tick in its middle, then its device moved by the key `m`; a length that is none
#             typed into the form, and Escape there; a wire pulled from a pin and from a
#             wire's end with the button held; the next move after the device's move.
#   F2390-Y*  the Cadence key file sourced in a child xschem: F3 is still the table's key and
#             brings the form up there (a display).
#   F2390-T*  the tables: the row of the key table, the Command palette's row; the key moved
#             by a key file, and taken off by one: what the sentences name (a child).
#
# Seen red on the code before: doc/claude/left_1915_batch/receipts/R15-B7a-fix.md.

set F_SUITE [file normalize [info script]]

# ── the fresh xschem (a child of the suite) ──────────────────────────────────────────────
# what a designer sees of the saved sheet: its wires and shapes with their attributes
# (xschem writes a wire's own net name, `lab=`, after the attributes on a line of its own, and a
# zero that came from a rounding as `-0`: neither is what a row is about)
proc f_recs {file} {
    set o {}
    if {[catch {set fd [open $file r]}]} { return nofile }
    set t [read $fd]
    close $fd
    foreach {all head attr} [regexp -all -inline -lineanchor {^([NLBAP] [^\{\n]*)\{([^\}]*)\}} $t] {
        regsub -all {\mlab=\S*} $attr {} attr
        regsub -all {(^| )-0(?= |$)} $head {\10} head
        lappend o "[string trim $head] {[join $attr { }]}"
    }
    lsort $o
}
proc f_opts {} { set o {} ; foreach k [lsort [array names ::command_options]] { lappend o $k $::command_options($k) } ; return $o }
if {[info exists ::env(T2390_CHILD)]} {
    set ::autosave_backup 0
    set ::no_recent_files 1
    after 100000 { puts "CHILD deadman" ; flush stdout ; catch {xschem set_modify 0} ; exit 3 }
    switch -- $::env(T2390_CHILD) {
        plain {
            puts "CHILD opts [f_opts]"
            foreach c {wire line rect arc circle polygon} { puts "CHILD prop $c {[command_options_prop $c]}" }
        }
        replay {
            xschem load $::env(T2390_SHEET)
            set ok [replay_action_log_run $::env(T2390_LINES)]
            update idletasks
            puts "CHILD replay $ok"
            puts "CHILD opts [f_opts]"
            puts "CHILD ml [xschem get manhattan_lines] $::orthogonal_wiring"
            puts "CHILD cmd {[xschem get command_active]}"
            xschem save
            puts "CHILD recs [f_recs $::env(T2390_SHEET)]"
        }
        keys {
            # the Command window's stand-in, the key as the drawing area hands it on
            proc ciw_echo {line {tag {}}} { lappend ::TOLD $line ; return }
            proc press {k} {
                set ::TOLD {}
                xschem callback .drw 2 300 300 $k 0 0 0 ; xschem callback .drw 3 300 300 $k 0 0 0
                catch {update idletasks}
                list [llength $::TOLD] [lindex $::TOLD 0] [xschem get statusmsg]
            }
            xschem load $::env(T2390_SHEET)
            xschem callback .drw 6 300 300 0 0 0 0
            puts "CHILD key0 [command_options_key]"
            puts "CHILD moved [load_input_bindings_file $::env(T2390_KEYS)] [command_options_key]"
            puts "CHILD f4 [press 65473]"
            set s0 [xschem get statusmsg]
            set r [press 65472]
            puts "CHILD f3 [lindex $r 0] [expr {[lindex $r 2] eq $s0}]"
            xschem select wire 0
            xschem callback .drw 2 300 300 109 0 0 0
            puts "CHILD move {[xschem get command_active]} [press 65473]"
            xschem callback .drw 2 300 300 65307 0 0 0 ; catch {xschem abort_operation} ; xschem unselect_all
            puts "CHILD off [load_input_bindings_file $::env(T2390_KEYS2)] {[command_options_key]}"
            set s0 [xschem get statusmsg]
            set r [press 65473]
            puts "CHILD f4off [lindex $r 0] [expr {[lindex $r 2] eq $s0}]"
            set ::TOLD {}
            command_options_form
            puts "CHILD palette [list [llength $::TOLD] [lindex $::TOLD 0] [xschem get statusmsg]]"
        }
        cadence {
            xschem load $::env(T2390_SHEET)
            if {[catch {uplevel #0 [list source [file join $::env(T2390_REPO) src cadence_style_rc]]} e]} { puts "CHILD rc raised $e" }
            catch {update}
            set row {} ; foreach l [xschem bindings dump] { if {[string match *65472* $l]} { lappend row [string trim $l] } }
            puts "CHILD row $row"
            puts "CHILD tk {[bind .drw <Key-F3>]}"
            puts "CHILD set $::persistent_command $::cadence_compat $::tabbed_interface"
            focus -force .drw ; catch {update}
            xschem callback .drw 6 300 300 0 0 0 0
            xschem callback .drw 2 300 300 119 0 0 0
            puts "CHILD w {[xschem get command_active]} [winfo exists .cmdopt]"
            # F3 as the drawing area's own binding hands it on
            event generate .drw <KeyPress> -keysym F3 -x 300 -y 300
            catch {update}
            puts "CHILD f3 [winfo exists .cmdopt] {[expr {[winfo exists .cmdopt] ? [wm title .cmdopt] : {}}]}"
            xschem callback .drw 2 300 300 65307 0 0 0 ; xschem callback .drw 2 300 300 65307 0 0 0
            catch {update}
            puts "CHILD esc {[xschem get command_active]} [winfo exists .cmdopt]"
        }
    }
    flush stdout
    xschem set_modify 0
    exit 0
}

source [file join [file dirname [info script]] scratch.tcl]
set scratch [test_scratch f3_command_options_2390]
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
set LOG [expr {![catch {xschem get actionlog_filename} lf_] && $lf_ ne {}}]
set fail 0 ; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name" ; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL" ; incr fail }
}
proc group {name script} {
    if {[catch {uplevel 1 $script} e] == 1} {
        puts "FAIL: group $name ABORTED -> $e : FAIL"
        puts $::errorInfo
        incr ::fail
    }
}
set ::autosave_backup 0
set ::no_recent_files 1
# the window's own size, before the first sheet (a test home that other suites used hands on
# the last window's size, and the places below are pixels of this window)
if {$GUI} {
    wm geometry . {}
    set h0 -1
    for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
}
# the settings this xschem came up with (the stock profile puts them back)
foreach v {cadence_compat fluid_editing orthogonal_wiring autotrim_wires intuitive_interface persistent_command enable_stretch infix_interface} {
    set SHIPPED($v) [set ::$v]
}
set OPTS0 [f_opts]

# the scratch sheet: one wire far from where the rows draw
set SHEET [file join $scratch sheet.sch]
set HEAD "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}\nN 2000 2000 2100 2000 {}"
proc wfile {p body} { set f [open $p w] ; puts $f $body ; close $f }
wfile $SHEET $HEAD

proc stock {} {
    foreach v [array names ::SHIPPED] { set ::$v $::SHIPPED($v) }
    catch {xschem set intuitive_interface $::SHIPPED(intuitive_interface)}
}
# the settings of the user's form that these gestures read (src/cadence_style_rc)
proc user {} {
    foreach v {cadence_compat fluid_editing orthogonal_wiring autotrim_wires intuitive_interface persistent_command} { set ::$v 1 }
    set ::enable_stretch 0 ; set ::infix_interface 0
    catch {xschem set intuitive_interface 1}
}
# every option as a new session has it, no form
proc plain {} {
    catch {command_options_down}
    foreach {k v} $::OPTS0 { set ::command_options($k) $v }
    set ::command_options_place {}
}
# the sheet as written, nothing under way, the view the places are worked out for
proc begin {profile} {
    catch {xschem abort_operation}
    xschem set_modify 0
    xschem clear force
    wfile $::SHEET $::HEAD
    $profile
    plain
    xschem load $::SHEET
    xschem unselect_all
    catch {xschem set manhattan_lines 0}
    xschem zoom_box -300 -300 700 500
    update idletasks
}
proc scr {x y} {
    set xo [xschem get xorigin] ; set yo [xschem get yorigin] ; set zm [xschem get zoom]
    list [expr {int(round(($x + $xo) / $zm))}] [expr {int(round(($y + $yo) / $zm))}]
}
set LAST {300 300}
set CV .drw
proc hover {x y} { lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy] ; xschem callback $::CV 6 $sx $sy 0 0 0 0 ; update idletasks }
proc click {x y} {
    lassign [scr $x $y] sx sy ; set ::LAST [list $sx $sy]
    xschem callback $::CV 6 $sx $sy 0 0 0 0 ; xschem callback $::CV 4 $sx $sy 0 1 0 0
    xschem callback $::CV 5 $sx $sy 0 1 0 256 ; update idletasks
}
proc key {k {st 0}} { lassign $::LAST mx my ; xschem callback $::CV 2 $mx $my $k 0 0 $st ; xschem callback $::CV 3 $mx $my $k 0 0 $st ; update idletasks }
proc f3 {} { key 65472 }
proc esc {} { key 65307 }
proc active {} { xschem get command_active }
proc up {} { expr {$::GUI && [winfo exists .cmdopt]} }
# the sheet saved, and its wires and shapes as the file holds them
proc recs {} { xschem save ; f_recs $::SHEET }
# ... without the wire the sheet came with
proc mine {} { set o {} ; foreach r [recs] { if {$r ne {N 2000 2000 2100 2000 {}}} { lappend o $r } } ; return $o }
# the records a step added to those of before
proc gained {before} { set o {} ; foreach r [recs] { if {$r ni $before} { lappend o $r } } ; return $o }
# what the Command window was told and the window's short line, around a script
set ::TOLD {}
rename ciw_echo f_ciw_echo
proc ciw_echo {line {tag {}}} { lappend ::TOLD $line ; catch {f_ciw_echo $line $tag} ; return }
proc sline {} { xschem get statusmsg }
# the session log's lines a step gained, without the reports that timers write
proc logsize {} { set f [xschem get actionlog_filename] ; expr {$f ne {} && [file exists $f] ? [file size $f] : -1} }
proc loggained {n} {
    xschem log_action {# end of the steps}
    set fd [open [xschem get actionlog_filename]] ; seek $fd $n ; set t [read $fd] ; close $fd
    set o {}
    foreach l [split $t \n] { if {[string trim $l] ne {} && ![string match {#=*} $l] && $l ne {# end of the steps}} { lappend o $l } }
    return $o
}
# a child xschem with no display: {ran, its lines}
proc child {mode args} {
    set out [file join $::scratch child_[incr ::childn].txt]
    set ::env(T2390_CHILD) $mode
    foreach {k v} $args { set ::env($k) $v }
    set opt [expr {$mode eq {cadence} ? {} : {--nogui}}]
    set rc [catch {exec timeout 110 [info nameofexecutable] {*}$opt --pipe -q --nolog --script $::F_SUITE > $out 2>@1} err]
    unset ::env(T2390_CHILD) ; foreach {k v} $args { unset ::env($k) }
    set t {} ; catch { set fd [open $out] ; set t [read $fd] ; close $fd }
    file delete $out
    set o {}
    foreach l [split $t \n] { if {[string match {CHILD *} $l]} { lappend o [string range $l 6 end] } }
    list [expr {!$rc}] $o
}
set childn 0
# the commands as the Tools menu starts them (they wait for their first click with every
# setting), each with the clicks that put one object down between two places
proc draw {cmd x1 y1 x2 y2} {
    switch -- $cmd {
        wire - line { xschem $cmd ; click $x1 $y1 ; click $x2 $y1 }
        rect { xschem rect ; click $x1 $y1 ; click $x2 $y2 }
        arc - circle { xschem $cmd ; click $x1 $y1 ; click $x2 $y1 ; click [expr {($x1 + $x2) / 2}] $y2 }
        polygon { xschem polygon ; click $x1 $y1 ; click $x2 $y1 ; click $x2 $y2 ; key 65293 }
    }
}
# the command over, however it rests
proc over {} { esc ; esc ; catch {xschem abort_operation} ; update idletasks }
# the sheet written again with `text` after its head, and loaded
proc body {text} {
    xschem set_modify 0 ; xschem clear force
    wfile $::SHEET "$::HEAD\n$text"
    xschem load $::SHEET ; xschem unselect_all
    xschem zoom_box -300 -300 700 500 ; update idletasks
}
# the wires of a list of records at or above the line y = 0 (the feed of the rows that move a
# device: what the move does below, at the device's other pin, is not their matter)
proc feed {recs} {
    set o {}
    foreach r $recs { if {[lindex $r 0] eq {N} && [lindex $r 2] <= 0 && [lindex $r 4] <= 0} { lappend o $r } }
    return $o
}
# the wires of a list of records that are neither horizontal nor vertical
proc slanted {recs} {
    set o {}
    foreach r $recs { if {[lindex $r 0] eq {N} && [lindex $r 1] != [lindex $r 3] && [lindex $r 2] != [lindex $r 4]} { lappend o $r } }
    return $o
}

# ── the engine's name of the command that is active ───────────────────────────────────────
group A {
    begin user
    set a [list [active]]
    xschem wire ; lappend a [active]
    click 0 0 ; lappend a [active]
    click 100 0 ; lappend a [active]
    esc ; lappend a [active]
    esc ; lappend a [active]
    check "F2390-A1 THE WIRE COMMAND IS ACTIVE FROM ITS START TO ITS END, the user's settings (nothing under way; started and waiting for its first click; a piece in hand; a piece put down and the next in hand; after Escape; after a second Escape)" \
        $a {{} wire wire wire {} {}}
    begin user
    xschem line ; set a [list [active]]
    click 0 100 ; lappend a [active]
    click 100 100 ; lappend a [active]
    esc ; lappend a [active] [xschem get last_command]
    esc ; lappend a [active]
    check "F2390-A2 THE LINE COMMAND, the user's settings: active while it waits, with a piece in hand and after a piece is down; after ONE Escape the command rests (`persistent_command`: the next click begins a line) and is still the active one; the second Escape ends it" \
        $a {line line line line 4 {}}
    begin stock
    set a {}
    foreach {cmd nm} {rect rect arc arc circle circle polygon polygon} {
        xschem $cmd ; lappend a [active]
        click 0 0 ; lappend a [active]
        over ; lappend a [active]
    }
    check "F2390-A3 THE SHAPES, the stock settings: each is active while it waits for its first click and with its first point down, and is over after Escape (rectangle, arc, circle, polygon: waiting, begun, over)" \
        $a {rect rect {} arc arc {} circle circle {} polygon polygon {}}
    begin user
    xschem snap_wire ; set a [list [active]]
    over
    xschem select wire 0 ; hover 2050 2000
    key 109 ; lappend a [active]
    over
    xschem select wire 0 ; hover 2050 2000
    key 99 ; lappend a [active]
    over
    xschem zoom_box ; lappend a [active]
    over
    check "F2390-A4 THE SNAP WIRE IS THE WIRE; a move is `move`, a copy `copy`, a zoom box that waits `other`" $a {wire move copy other}
    begin user
    xschem line ; click 0 100 ; click 100 100 ; esc
    set a [list [active] [xschem get last_command]]
    xschem zoom_box ; lappend a [active] [xschem get last_command]
    over
    check "F2390-A5 A ZOOM BOX STARTED WHILE THE LINE COMMAND RESTS ENDS THE LINE COMMAND (the engine forgets the command that rested), and the name follows: the line, then the zoom box, a command with no options" $a {line 4 other 0}
}

# ── an option read and set ───────────────────────────────────────────────────────────────
group O {
    begin stock
    check "F2390-O1 THE OPTIONS AS A SESSION STARTS: nothing thick, nothing dashed, the length 5, no fill attribute" \
        [f_opts] {arc,dash 5 arc,dashed 0 arc,fill {} arc,thick 0 line,dash 5 line,dashed 0 line,thick 0 polygon,dash 5 polygon,dashed 0 polygon,fill {} polygon,thick 0 rect,dash 5 rect,dashed 0 rect,fill {} rect,thick 0 wire,thick 0}
    set a {}
    foreach c {wire line rect arc circle polygon} { lappend a [command_options_prop $c] }
    check "F2390-O2 with nothing set the engine is given no attribute for any command" $a {{} {} {} {} {} {}}
    command_option wire thick 1 ; command_option line dashed 1 ; command_option line dash 08
    command_option rect fill false ; command_option rect thick true ; command_option circle fill full ; command_option circle dashed 1
    command_option polygon fill true
    set a {}
    foreach c {wire line rect arc circle polygon} { lappend a [command_options_prop $c] }
    check "F2390-O3 WHAT IS SET IS WHAT THE ENGINE IS GIVEN, spelled as it is typed into the property form (a wire thick; a line dashed at a length typed as `08`; a rectangle thick and with no fill; the circle's options are the arc's; a polygon filled as its layer)" \
        $a {bus=true dash=8 {bus=true fill=false} {dash=5 fill=full} {dash=5 fill=full} fill=true}
    check "F2390-O4 an option is read back (`command_option <command> <option>`)" \
        [list [command_option wire thick] [command_option line dash] [command_option arc fill] [command_option circle fill]] {1 8 full full}
    set a {}
    foreach bad {{wire dashed 1} {wire fill full} {move thick 1} {line thick maybe} {line dash 0} {line dash 100} {line dash 5x} {line dash -3} {rect fill half} {line fill full}} {
        set before [f_opts]
        lappend a [list [catch {command_option {*}$bad}] [expr {[f_opts] eq $before}]]
    }
    check "F2390-O5 WHAT IS NO OPTION IS REFUSED AND CHANGES NOTHING (a wire has no dash and no fill; a move has no options; a tick that is neither 0 nor 1; a length of 0, of 100, with a letter, below 0; a fill that is none of the three; a line has no fill): each raises, every option as before" \
        $a {{1 1} {1 1} {1 1} {1 1} {1 1} {1 1} {1 1} {1 1} {1 1} {1 1}}
    plain
    catch {command_option move thick 1} e
    set names {} ; regexp {\(commands: ([^;]*);} $e -> names
    set a [list [split [string map {{, } ,} $names] ,]]
    foreach c {wire snap_wire line rect rectangle arc circle polygon} { lappend a [catch {command_option $c thick}] }
    catch {command_option line dash {}} e
    lappend a $e
    check "F2390-O6 THE SENTENCE OF A COMMAND WITH NO OPTIONS LISTS EVERY COMMAND THE VERB TAKES, and each of them is taken; an empty length is refused by its name (the commands named; each read without an error; the sentence for an empty length)" \
        $a {{wire snap_wire line rect rectangle arc circle polygon} 0 0 0 0 0 0 0 0 {command_option line dash: an empty length is no whole number from 1 to 99}}
}

# ── each command: the first as before, the second with the attribute, the third plain ─────
# answers the three objects as saved, then: one `xschem undo` took the second and nothing else;
# the next took the first (the options set between them were no step); two `xschem redo` gave
# both back as they were
proc three {profile cmd opts} {
    begin $profile
    set r0 [recs]
    draw $cmd 0 0 100 60 ; over
    set first [gained $r0]
    foreach {o v} $opts { command_option $cmd $o $v }
    set held [recs]
    draw $cmd 0 100 100 160 ; over
    set second [gained $held]
    set both [recs]
    xschem undo ; set u1 [expr {[recs] eq $held}]
    xschem undo ; set u2 [expr {[recs] eq $r0}]
    xschem redo ; xschem redo ; set u3 [expr {[recs] eq $both}]
    plain
    set held2 [recs]
    draw $cmd 0 200 100 260 ; over
    set third [gained $held2]
    list $first $second $third $u1 $u2 $u3
}
group S {
    foreach profile {stock user} {
        check "F2390-S1 ($profile) A WIRE, started as the Tools menu starts it: plain; `thick` set, the next one carries `bus=true` in the saved sheet; the option taken off, the third is plain; one undo takes the second and leaves the first as it was, the next takes the first (setting the option was no step), redo twice gives both back (first, second, third, the three undo answers)" \
            [three $profile wire {thick 1}] {{{N 0 0 100 0 {}}} {{N 0 100 100 100 {bus=true}}} {{N 0 200 100 200 {}}} 1 1 1}
        check "F2390-S2 ($profile) A LINE: plain; dashed at 7 and thick, the next one carries both; plain again" \
            [three $profile line {dashed 1 dash 7 thick 1}] {{{L 4 0 0 100 0 {}}} {{L 4 0 100 100 100 {bus=true dash=7}}} {{L 4 0 200 100 200 {}}} 1 1 1}
        check "F2390-S3 ($profile) A RECTANGLE: plain; dashed, thick and with no fill; plain again" \
            [three $profile rect {dashed 1 thick 1 fill false}] {{{B 4 0 0 100 60 {}}} {{B 4 0 100 100 160 {bus=true dash=5 fill=false}}} {{B 4 0 200 100 260 {}}} 1 1 1}
        set r [three $profile arc {dashed 1 fill full}]
        check "F2390-S4 ($profile) AN ARC: plain; dashed and filled solid; plain again (the attributes of the three; the three undo answers)" \
            [list [lindex $r 0 0 end] [lindex $r 1 0 end] [lindex $r 2 0 end] [lrange $r 3 5]] {{} {dash=5 fill=full} {} {1 1 1}}
        set r [three $profile circle {thick 1 fill true}]
        check "F2390-S5 ($profile) A CIRCLE reads the arc's options: plain; thick and filled as its layer; plain again (the attributes of the three; the three undo answers; the sweep of the second)" \
            [list [lindex $r 0 0 end] [lindex $r 1 0 end] [lindex $r 2 0 end] [lrange $r 3 5] [lindex $r 1 0 6]] {{} {bus=true fill=true} {} {1 1 1} 360}
        check "F2390-S6 ($profile) A POLYGON: plain; dashed at 3, thick, filled solid; plain again" \
            [three $profile polygon {dashed 1 dash 3 thick 1 fill full}] {{{P 4 4 0 0 100 0 100 60 0 0 {}}} {{P 4 4 0 100 100 100 100 160 0 100 {bus=true dash=3 fill=full}}} {{P 4 4 0 200 100 200 100 260 0 200 {}}} 1 1 1}
    }
    # the stock keys begin a wire and a rectangle at the pointer
    begin stock
    command_option wire thick 1 ; command_option rect dashed 1
    set r0 [recs]
    hover 0 0 ; key 119 ; click 100 0 ; over
    set a [gained $r0]
    set r0 [recs]
    hover 0 100 ; key 114 ; click 100 160 ; over
    lappend a {*}[gained $r0]
    check "F2390-S7 THE STOCK KEYS, which begin at the pointer (`w`, then one click; `r`, then one click), with `thick` set for the wire and `dashed` for the rectangle" \
        $a {{N 0 0 100 0 {bus=true}} {B 4 0 100 100 160 {dash=5}}}
    begin stock
    xschem wire 0 0 100 0 ; xschem line 0 100 100 100 ; xschem rect 0 200 100 260
    command_option wire thick 1 ; command_option line dashed 1 ; command_option rect fill full
    xschem wire 0 300 100 300 ; xschem line 0 400 100 400 ; xschem rect 0 500 100 560
    check "F2390-S8 A SCRIPT'S COORDINATE FORMS ASK FOR NO OPTION (`xschem wire 0 300 100 300` with `thick` set stores a plain wire; the same for a line and a rectangle), and what stood on the sheet before the options were set is as it was" \
        [lrange [recs] 0 5] {{B 4 0 200 100 260 {}} {B 4 0 500 100 560 {}} {L 4 0 100 100 100 {}} {L 4 0 400 100 400 {}} {N 0 0 100 0 {}} {N 0 300 100 300 {}}}
    plain
    # the tidy of the wires (`autotrim_wires`: at every piece drawn and at a load)
    begin user
    xschem wire 0 0 100 0 ; xschem wire 100 0 200 0 -1 {bus=true} ; xschem wire 200 0 300 0 -1 {bus=true} ; xschem wire 300 0 400 0
    xschem wire 0 100 100 100 ; xschem wire 100 100 200 100
    xschem trim_wires
    set a [list [mine]]
    xschem load $::SHEET ; update idletasks
    xschem wire 0 200 100 200
    lappend a [mine]
    check "F2390-S9 TWO PIECES IN ONE LINE OF WHICH ONE IS THICK STAY TWO WIRES when the wires are tidied, and after the sheet is loaded again and a wire is drawn (plain, thick, thick, plain in one line: the two thick ones become one, the plain ones stay as they are; two plain ones in one line still become one)" \
        $a {{{N 0 0 100 0 {}} {N 0 100 200 100 {}} {N 100 0 300 0 {bus=true}} {N 300 0 400 0 {}}} {{N 0 0 100 0 {}} {N 0 100 200 100 {}} {N 0 200 100 200 {}} {N 100 0 300 0 {bus=true}} {N 300 0 400 0 {}}}}
    begin user
    xschem wire 0 300 400 300 ; xschem wire 100 300 200 300 -1 {bus=true}
    xschem wire 0 400 400 400 -1 {bus=true} ; xschem wire 100 400 200 400
    xschem trim_wires
    check "F2390-S10 A PIECE PUT DOWN ALONG A WIRE OF THE OTHER THICKNESS HAS ITS STRETCH: a thick piece along a plain wire leaves plain, thick, plain; a plain piece along a thick wire leaves thick, plain, thick (before, the piece went into the wire that covered it)" \
        [mine] {{N 0 300 100 300 {}} {N 0 400 100 400 {bus=true}} {N 100 300 200 300 {bus=true}} {N 100 400 200 400 {}} {N 200 300 400 300 {}} {N 200 400 400 400 {bus=true}}}
}

# ── the corner style ─────────────────────────────────────────────────────────────────────
group C {
    begin stock
    set a {}
    foreach ml {1 2 0} {
        set r0 [recs]
        xschem wire ; click 0 0 ; xschem set manhattan_lines $ml ; lappend a [xschem get manhattan_lines]
        click 100 60 ; over
        lappend a [gained $r0]
        begin stock
    }
    check "F2390-C1 THE CORNER STYLE SET WHILE A WIRE IS IN HAND IS WHAT THE NEXT PIECE DOES (`xschem set manhattan_lines`): 1 the horizontal piece first, 2 the vertical piece first, 0 one straight piece" \
        $a {1 {{N 0 0 100 0 {}} {N 100 0 100 60 {}}} 2 {{N 0 0 0 60 {}} {N 0 60 100 60 {}}} 0 {{N 0 0 100 60 {}}}}
    xschem set manhattan_lines 7
    check "F2390-C2 a value that is none of the three is taken as 0" [xschem get manhattan_lines] 0
}

# ── a device moved with its wires, its feed two pieces in one line ───────────────────────
# A resistor whose upper pin ends a horizontal feed, a label at the feed's other end and one at
# the lower pin. The pass that gives a moved pin its exit stub slides the piece at the pin one
# grid along the pin's normal and takes the end of every wire at that piece's far end along.
# Where the only wire that ends there goes on in the piece's own line (the other piece of a
# feed that changes thickness, which the tidy of the wires keeps apart), that wire would be left
# with one end moved sideways: there the pass declines. Every other far end is taken along as
# it always was.
set MDEV "C {devices/lab_pin.sym} 0 0 0 0 {name=l1 lab=A}\nC {devices/res.sym} 200 30 0 0 {name=R1 value=1k}\nC {devices/lab_pin.sym} 200 60 0 0 {name=l2 lab=Z}"
# the same with the lower pin's label on a wire of its own (a move by a verb lays no wire
# between two pins that part), for the rows that read both pins
set MDEV2 "C {devices/lab_pin.sym} 0 0 0 0 {name=l1 lab=A}\nC {devices/res.sym} 200 30 0 0 {name=R1 value=1k}\nN 200 60 200 120 {}\nC {devices/lab_pin.sym} 200 120 0 0 {name=l2 lab=Z}"
# the resistor turned, its pins left and right: the feed comes down onto the right pin
set MDEVR "C {devices/lab_pin.sym} 230 -200 0 0 {name=l1 lab=A}\nC {devices/res.sym} 200 0 1 0 {name=R1 value=1k}\nN 110 0 170 0 {}\nC {devices/lab_pin.sym} 110 0 0 0 {name=l2 lab=Z}"
set MFEED [list \
    "N 0 0 100 0 {}\nN 100 0 200 0 {bus=true}" \
    "N 0 0 100 0 {bus=true}\nN 100 0 200 0 {}"]
set MFEEDR [list \
    "N 230 -200 230 -100 {}\nN 230 -100 230 0 {bus=true}" \
    "N 230 -200 230 -100 {bus=true}\nN 230 -100 230 0 {}"]
# the nets of the resistor's two pins, by the pins' names
proc rnets {} {
    xschem rebuild_connectivity 0
    set o {}
    foreach {p n} [lrange [xschem instance_nodemap R1] 1 end] { dict set o $p $n }
    return $o
}
# one move by verbs: the feed as saved after it; the slanted wires of the moved, the undone and
# the redone sheet; one undo gave the sheet back; one redo gave the moved sheet; the nets of the
# resistor's pins after the move
proc mmove {trim wires sel dx dy {dev {}}} {
    begin user ; set ::autotrim_wires $trim
    body "$wires\n[expr {$dev eq {} ? $::MDEV : $dev}]"
    set r0 [mine]
    if {$sel eq {all}} { xschem select_all } else { xschem select instance $sel }
    xschem move_objects $dx $dy stretch ; xschem unselect_all
    set r1 [mine]
    set nets [rnets]
    xschem undo ; set ru [mine]
    xschem redo ; set rr [mine]
    list [feed $r1] [llength [concat [slanted $r1] [slanted $ru] [slanted $rr]]] [expr {$ru eq $r0}] [expr {$rr eq $r1}] $nets
}
# two moves one after the other: the resistor 60 to the right, then `sel` by dx dy: the second
# move changed the sheet; the slanted wires after the first and after the second; the nets of
# the resistor's pins after the second
proc mnext {trim enforce wires sel dx dy} {
    begin user ; set ::autotrim_wires $trim
    set fe0 $::fluid_enforce_invariants ; set ::fluid_enforce_invariants $enforce
    body "$wires\n$::MDEV2"
    xschem select instance R1 ; xschem move_objects 60 0 stretch ; xschem unselect_all
    set r1 [mine]
    xschem select instance $sel ; xschem move_objects $dx $dy stretch ; xschem unselect_all
    set r2 [mine]
    set nets [rnets]
    set ::fluid_enforce_invariants $fe0
    list [expr {$r2 ne $r1}] [llength [concat [slanted $r1] [slanted $r2]]] $nets
}
group M {
    set a {}
    foreach wires $MFEED { set m [mmove 1 $wires R1 60 0] ; lappend a [lreplace $m 4 4 [dict get [lindex $m 4] P]] }
    check "F2390-M1 A DEVICE MOVED WITH ITS WIRES, ITS FEED TWO PIECES IN ONE LINE, the user's settings, the resistor 60 to the right: a plain piece then a thick one, and a thick then a plain, stay one straight run to the pin, each piece as thick as it was; nothing slanted in the moved, the undone or the redone sheet, one undo step, the pin still on the net of the feed (for each: the wires as saved, slanted wires, the undo, the redo, the pin's net)" \
        $a {{{{N 0 0 100 0 {}} {N 100 0 260 0 {bus=true}}} 0 1 1 A} {{{N 0 0 100 0 {bus=true}} {N 100 0 260 0 {}}} 0 1 1 A}}
    set n 0 ; set bad {} ; set steps 0
    foreach trim {1 0} {
        foreach wires $MFEED {
            foreach {sel dx dy} {R1 60 0 R1 -60 0 R1 0 -50 R1 0 50 all 30 30} {
                if {$trim && $sel eq {R1} && $dx == 60} { continue }
                lassign [mmove $trim $wires $sel $dx $dy] r1 sl u r nets
                incr steps ; incr n $sl
                if {$sl || !$u || !$r || [dict get $nets P] ne {A}} { lappend bad [list $trim $wires $sel $dx $dy $r1 $sl $u $r $nets] }
            }
        }
    }
    check "F2390-M2 ... AND EVERY OTHER WAY: the same two feeds with `autotrim_wires` on and off, the resistor moved left, right, up and down and the whole sheet moved: no wire that is neither horizontal nor vertical in any moved, undone or redone sheet, one undo step each, the pin on the net of the feed after each (moves made; slanted wires; the moves that went wrong)" \
        [list $steps $n $bad] {18 0 {}}
    # the trace of the move says what the pass did
    set TR [file join $scratch trace.txt]
    proc traced {wires} {
        begin user
        body "$wires\n$::MDEV"
        xschem fluid_trace start $::TR
        xschem select instance R1 ; xschem move_objects 60 0 stretch ; xschem unselect_all
        xschem fluid_trace stop
        set t {} ; catch { set fd [open $::TR] ; set t [read $fd] ; close $fd }
        file delete $::TR
        set dec [regexp -all -lineanchor {^FLTRACE exitstub: DECLINE [^\n]* a bare joint in the leg's line} $t]
        list [expr {$dec > 0}] [expr {[regexp -all -lineanchor {^FLTRACE exitstub: } $t] == $dec}] [feed [mine]]
    }
    check "F2390-M3 THE TRACE OF THE MOVE SAYS WHAT THE PASS THAT MAKES THE EXIT STUB DID: with a plain and a thick piece in one line it says that the far end is a bare joint in the leg's line and declines, that line is all it says of the leg, and nothing is slid; with a stem alone at the far end (a corner) it says no such thing and slides the piece with the stem's end, the exit stub at the pin, as it always did (the joint: declined, no other line of the pass, the wires; the corner: declined, the wires)" \
        [list [traced [lindex $MFEED 0]] [lreplace [traced "N 100 0 200 0 {}\nN 100 -80 100 0 {}"] 1 1]] \
        {{1 1 {{N 0 0 100 0 {}} {N 100 0 260 0 {bus=true}}}} {0 {{N 100 -10 260 -10 {}} {N 100 -80 100 -10 {}} {N 260 -10 260 0 {}}}}}
    # the next move after a move at the joint
    set steps 0 ; set bad {}
    foreach trim {1 0} {
        foreach enforce {1 0} {
            foreach wires $MFEED {
                foreach {sel dx dy} {R1 0 -50 R1 40 0 l1 0 -40 l1 -40 0} {
                    lassign [mnext $trim $enforce $wires $sel $dx $dy] made sl nets
                    incr steps
                    if {!$made || $sl || $nets ne {P A M Z}} { lappend bad [list $trim $enforce $wires $sel $dx $dy $made $sl $nets] }
                }
            }
        }
    }
    check "F2390-M4 THE NEXT MOVE AFTER A MOVE AT THE JOINT IS MADE AND EVERY PIN STAYS ON ITS NET: the resistor 60 to the right, then at once the resistor again (up, further right) or the label at the feed's other end (up, left); the two feeds, `autotrim_wires` on and off, the refusal of a move that changes nets (`fluid_enforce_invariants`) on and off: the second move changes the sheet, no wire is slanted after either move, the resistor's upper pin is on the net of the feed and its lower pin on its own (pairs of moves; those that went wrong)" \
        [list $steps $bad] {32 {}}
    # a wire slanted as its author drew it, at the far end of the piece at the pin
    begin user
    body "N 100 0 200 0 {}\nN 0 -50 100 0 {}\nC {devices/lab_pin.sym} 0 -50 0 0 {name=l1 lab=A}\nC {devices/res.sym} 200 30 0 0 {name=R1 value=1k}\nC {devices/lab_pin.sym} 200 60 0 0 {name=l2 lab=Z}"
    set r0 [mine]
    xschem select instance R1 ; xschem move_objects 60 0 stretch ; xschem unselect_all
    set r1 [mine]
    set nets [rnets]
    xschem undo
    check "F2390-M5 A WIRE SLANTED AS IT WAS DRAWN, AT THE FAR END OF THE PIECE AT THE PIN, IS NO JOINT IN THE PIECE'S LINE: the resistor 60 to the right: the move is made as it always was, the piece one grid out with its exit stub at the pin and the slanted wire's end taken along; the pin on the net of the feed; one undo step (the wires as saved; the upper pin's net; the undo)" \
        [list [feed $r1] [dict get $nets P] [expr {[mine] eq $r0}]] {{{N 0 -50 100 -10 {}} {N 100 -10 260 -10 {}} {N 260 -10 260 0 {}}} A 1}
    # a pin whose normal lies: the resistor turned, the feed coming down onto its right pin
    set n 0 ; set bad {} ; set steps 0 ; set first {}
    foreach trim {1 0} {
        foreach wires $MFEEDR {
            foreach {sel dx dy} {R1 0 60 R1 0 -50 R1 50 0 R1 -50 0 all 30 30} {
                lassign [mmove $trim $wires $sel $dx $dy $MDEVR] r1 sl u r nets
                if {!$steps} { set first [list [slanted $r1] $nets] }
                incr steps ; incr n $sl
                if {$sl || !$u || !$r || [dict get $nets P] ne {A} || [dict get $nets M] ne {Z}} { lappend bad [list $trim $wires $sel $dx $dy $sl $u $r $nets] }
            }
        }
    }
    check "F2390-M6 A PIN WHOSE NORMAL LIES: the resistor turned a quarter, a feed of two pieces in one line (a plain and a thick one, both ways) coming down onto its right pin; `autotrim_wires` on and off; the resistor moved down, up, right and left and the whole sheet moved: no wire that is neither horizontal nor vertical in any moved, undone or redone sheet, one undo step each, both pins on their nets after each (moves made; slanted wires; the moves that went wrong; the first move's slanted wires and nets)" \
        [list $steps $n $bad $first] {20 0 {} {{} {P A M Z}}}
    # a T one of whose halves is thick: a stem stands at the joint, so the joint is not bare
    proc ttraced {wires} {
        begin user
        body "$wires\n$::MDEV"
        xschem fluid_trace start $::TR
        xschem select instance R1 ; xschem move_objects 60 0 stretch ; xschem unselect_all
        xschem fluid_trace stop
        set t {} ; catch { set fd [open $::TR] ; set t [read $fd] ; close $fd }
        file delete $::TR
        list [regexp -all -lineanchor {^FLTRACE exitstub: DECLINE} $t] [expr {[lsearch -glob [mine] {N 260 -10 260 0 *}] >= 0}] [dict get [rnets] P]
    }
    check "F2390-M7 A T ONE OF WHOSE HALVES IS THICK IS NO BARE JOINT: a bar of a thick and a plain half with a stem at the joint, the resistor at the bar's end 60 to the right, with the plain half at the pin and with the thick one: the trace holds no line of a decline, the exit stub stands at the pin, the pin is on the net of the feed (decline lines; the stub; the pin's net; twice)" \
        [list [ttraced "N 0 0 100 0 {bus=true}\nN 100 0 200 0 {}\nN 100 -80 100 0 {}"] [ttraced "N 0 0 100 0 {}\nN 100 0 200 0 {bus=true}\nN 100 -80 100 0 {}"]] {{0 1 A} {0 1 A}}
    plain
}

# ── a rectangle on the pin layer of a symbol ─────────────────────────────────────────────
group B {
    set SYM [file join $scratch pins.sym]
    set a {}
    foreach {where layer} {sym 5 sym 4 sch 5} {
        begin stock
        if {$where eq {sym}} {
            xschem set_modify 0 ; xschem clear force
            wfile $SYM "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit}\nV {}\nS {}\nF {}\nE {}"
            xschem load $SYM ; xschem unselect_all
            xschem zoom_box -300 -300 700 500 ; update idletasks
        }
        foreach {o v} {thick 1 dashed 1 dash 7 fill full} { command_option rect $o $v }
        xschem set rectcolor $layer
        xschem rect ; click 0 0 ; click 20 20 ; over
        xschem set rectcolor 4
        xschem save
        set o {} ; foreach r [f_recs [expr {$where eq {sym} ? $SYM : $::SHEET}]] { if {[lindex $r 0] eq {B}} { lappend o $r } }
        lappend a $o
        xschem set_modify 0
    }
    begin stock
    file delete $SYM
    check "F2390-B1 A RECTANGLE DRAWN ON THE PIN LAYER OF A SYMBOL IS A PIN AND TAKES NO OPTION; on another layer of the symbol, and on the pin layer of a schematic, it takes them as every rectangle does (the rectangle's options set: thick, dashed at 7, solid; the saved rectangle of the symbol's layer 5, of its layer 4, of the schematic's layer 5)" \
        $a {{{B 5 0 0 20 20 {}}} {{B 4 0 0 20 20 {bus=true dash=7 fill=full}}} {{B 5 0 0 20 20 {bus=true dash=7 fill=full}}}}
}

# ── the form ─────────────────────────────────────────────────────────────────────────────
if {!$GUI} {
    puts "skip: F2390-D1 F2390-D2 F2390-D3 F2390-D4 F2390-D5 F2390-D6 F2390-D7 F2390-D8 F2390-D9 F2390-D10 F2390-D11 F2390-D12 F2390-D13 F2390-D14 F2390-D15 F2390-D16 F2390-D17 F2390-P1 F2390-P2 F2390-P3 F2390-W1 F2390-W2 F2390-W3 F2390-W4 F2390-K1 F2390-K2 F2390-K3 F2390-K4 F2390-K5 F2390-K6 F2390-K7 F2390-K8 F2390-Y1 -- the form, the forms that place, a second window, real keys and the Cadence key file need a display"
    group D0 {
        begin user
        xschem wire ; click 0 0
        set e [catch {command_options_form} r]
        check "F2390-D0 WITH NO DISPLAY the key's command brings up nothing and raises nothing (it answers 0; the wire stays in hand); an option is set by `command_option`" \
            [list $e $r [active]] {0 0 wire}
        over
    }
} else {
    # the widgets of the form by what they show
    proc shown {} {
        set o {}
        foreach c [winfo children .cmdopt.f] {
            switch -- [winfo class $c] {
                TCheckbutton - TRadiobutton { lappend o "[$c cget -text]=[expr {[$c instate selected] ? 1 : 0}]" }
                TEntry { lappend o "<[$c get]>" }
                TLabel { lappend o [$c cget -text]: }
            }
        }
        return $o
    }
    group D {
        begin user
        xschem wire ; click 0 0 ; click 100 0
        set a [list [up]]
        f3
        lappend a [up] [expr {[up] ? [wm title .cmdopt] : {}}] [expr {[up] ? [shown] : {}}]
        check "F2390-D1 A COMMAND STARTS WITH NO FORM, AND F3 BRINGS ITS FORM UP (a wire begun and one piece down: no form; after F3: the form, its title, what it shows with the user's settings)" \
            $a {0 1 {Wire options} {Thick=0 Corner: {as the pointer goes=1} {straight piece=0} {horizontal first=0} {vertical first=0}}}
        set served $::command_options_served
        .cmdopt.f.thick invoke
        click 200 0
        hover 220 40
        set a [list [up] [gained {}] [active]]
        check "F2390-D2 THE FORM STAYS UP WHILE THE COMMAND GOES ON, and its tick counts from the next piece on: `Thick` ticked after the first piece, the second piece put down (the form still up; the pieces as the sheet is saved; the command still active)" \
            [list [lindex $a 0] [lrange [lindex $a 1] 0 1] [lindex $a 2]] {1 {{N 0 0 100 0 {}} {N 100 0 200 0 {bus=true}}} wire}
        esc
        set a [list [up] [active]]
        check "F2390-D3 THE FORM COMES DOWN WHEN THE COMMAND ENDS (Escape with a wire in hand)" $a {0 {}}
        begin user
        xschem line ; click 0 100 ; f3
        set a [list [up] [expr {[up] ? [shown] : {}}]]
        click 100 100
        lappend a [up]
        esc
        lappend a [up] [active]
        esc
        lappend a [up] [active]
        check "F2390-D4 THE LINE'S FORM (what it shows), up after a piece is down, UP WHILE THE COMMAND RESTS after one Escape, down when the second Escape ends it" \
            $a {1 {Thick=0 {Dashed, length=0} <5>} 1 1 line 0 {}}
        begin user
        xschem wire ; click 0 0 ; f3
        set a [list [up]]
        xschem line
        hover 50 50
        lappend a [up] [active]
        over
        check "F2390-D5 ANOTHER COMMAND TAKES THE FORM DOWN (the wire's form up, the line started, the pointer moved: no form, the line active)" $a {1 0 line}
        begin stock
        set a {}
        foreach {cmd title} {rect {Rectangle options} arc {Arc options} circle {Circle options} polygon {Polygon options}} {
            xschem $cmd ; hover 0 0 ; f3
            lappend a [expr {[up] ? [wm title .cmdopt] : {none}}] [expr {[up] ? [shown] : {}}]
            over ; hover 10 10
            lappend a [up]
        }
        check "F2390-D6 THE SHAPES' FORMS, each brought up while its command waits for its first click (title, what it shows, down after Escape): a rectangle with no fill attribute is filled as its layer, an arc, a circle and a polygon are not" \
            $a [list {Rectangle options} {Thick=0 {Dashed, length=0} <5> Fill: {as the layer=1} none=0 solid=0} 0 \
                     {Arc options} {Thick=0 {Dashed, length=0} <5> Fill: none=1 {as the layer=0} solid=0} 0 \
                     {Circle options} {Thick=0 {Dashed, length=0} <5> Fill: none=1 {as the layer=0} solid=0} 0 \
                     {Polygon options} {Thick=0 {Dashed, length=0} <5> Fill: none=1 {as the layer=0} solid=0} 0]
        begin stock
        set r0 [recs]
        xschem rect ; hover 0 0 ; f3
        .cmdopt.f.dashed invoke ; .cmdopt.f.f2 invoke
        .cmdopt.f.dash delete 0 end ; .cmdopt.f.dash insert 0 9
        click 0 0 ; click 100 60
        hover 120 80
        set a [list [gained $r0] [up] [active] [command_option rect dash]]
        check "F2390-D7 A RECTANGLE WITH ITS FORM: `Dashed` and `solid` picked, the length 9 typed and not confirmed, the rectangle drawn: it carries all three, the length typed is the length in use, and the form is down with the shape put down" \
            $a {{{B 4 0 0 100 60 {dash=9 fill=full}}} 0 {} 9}
        begin user
        xschem wire ; click 0 0 ; f3
        set a {}
        catch {update}
        wm geometry .cmdopt [winfo reqwidth .cmdopt]x60 ; catch {update} ; after 60 ; catch {update}
        set b .cmdopt.b.close
        lappend a [expr {[winfo ismapped $b] && [winfo rooty $b] >= [winfo rooty .cmdopt] && [winfo rooty $b] + [winfo height $b] <= [winfo rooty .cmdopt] + [winfo height .cmdopt]}]
        lappend a [expr {[winfo rootx .cmdopt] >= 0 && [winfo rooty .cmdopt] >= 0 && [winfo rootx .cmdopt] + [winfo width .cmdopt] <= [winfo screenwidth .]}]
        $b invoke
        lappend a [up] [active]
        f3
        lappend a [up]
        over
        check "F2390-D8 CLOSE: the form dragged to 60 pixels of height keeps `Close` whole inside it; the form stands inside the screen; `Close` takes the form down and leaves the wire in hand; F3 brings it up again" \
            $a {1 1 0 wire 1}
        # the form put elsewhere, as a hand drags it: the corner of its frame, once the window
        # manager has it there
        proc dragged {x y} {
            wm geometry .cmdopt +$x+$y
            for {set i 0} {$i < 40 && ![string match "*+$x+$y" [wm geometry .cmdopt]]} {incr i} { catch {update} ; after 50 }
            catch {update}
            list [winfo rootx .cmdopt] [winfo rooty .cmdopt]
        }
        proc at {} { catch {update} ; for {set i 0} {$i < 40 && ![winfo ismapped .cmdopt]} {incr i} { catch {update} ; after 50 } ; list [winfo rootx .cmdopt] [winfo rooty .cmdopt] }
        begin user
        xschem wire ; click 0 0 ; f3
        set p0 [at]
        set p1 [dragged 60 400]
        esc ; esc
        set a [list [up] [expr {$p1 ne $p0}]]
        xschem wire ; click 0 100 ; f3
        lappend a [up] [expr {[up] && [at] eq $p1}]
        over
        xschem line ; click 0 200 ; f3
        lappend a [up] [expr {[up] && [at] eq $p1}]
        over
        check "F2390-D9 THE FORM COMES UP WHERE IT WAS DRAGGED TO: the wire's form dragged away from the corner, the wire ended; the next wire's form, and the form of a line after it, come up at that place (down; the drag moved it; up again; at the place; the line's form; at the place)" \
            $a {0 1 1 1 1 1}
        begin user
        xschem wire ; click 0 0 ; f3
        at
        set id [winfo id .cmdopt]
        set p1 [dragged 80 420]
        .cmdopt.f.thick invoke
        f3
        set a [list [up] [expr {[up] && [winfo id .cmdopt] eq $id}] [expr {[up] && [at] eq $p1}] [expr {[up] && [.cmdopt.f.thick instate selected]}] [active]]
        over
        check "F2390-D10 F3 WITH THE FORM UP FOR THE SAME COMMAND MAKES NO FORM ANEW: the same window stays, where it was dragged to, with its tick, the wire in hand (up; the same window; its place; the tick; the command)" \
            $a {1 1 1 1 wire}
        begin user
        xschem line ; click 0 100 ; f3
        at
        set h0 [winfo reqheight .cmdopt.status]
        wm geometry .cmdopt 110x[expr {[winfo reqheight .cmdopt] + 60}]
        for {set i 0} {$i < 40 && [winfo reqheight .cmdopt.status] <= $h0} {incr i} { catch {update} ; after 50 }
        set a [list [expr {[winfo reqheight .cmdopt.status] > $h0}] [expr {[winfo width .cmdopt.status] <= 120}]]
        over
        check "F2390-D11 THE LINE UNDER THE CHOICES WRAPS IN A FORM MADE NARROW: the form dragged to 110 pixels of width, the line takes more than its one line of height (taller; as narrow as the form)" \
            $a {1 1}
        begin user
        xschem line ; click 0 100 ; f3
        at
        .cmdopt.f.dash delete 0 end ; .cmdopt.f.dash insert 0 12
        set ::TOLD {}
        .cmdopt.b.close invoke
        set a [list [up] [active] [command_option line dash] [llength [lsearch -all -glob $::TOLD {Command options:*}]]]
        f3 ; at
        .cmdopt.f.dash delete 0 end ; .cmdopt.f.dash insert 0 0
        set ::TOLD {}
        .cmdopt.b.close invoke
        lappend a [up] [command_option line dash] [llength [lsearch -all -glob $::TOLD {Command options:*}]] [expr {[lsearch -inline -glob $::TOLD {Command options:*}] eq {Command options: `0` is no whole number from 1 to 99, so the dashes keep the length 12.}}]
        f3 ; at
        .cmdopt.f.dash delete 0 end ; .cmdopt.f.dash insert 0 34
        esc ; esc ; hover 40 140
        lappend a [up] [active] [command_option line dash]
        over
        check "F2390-D12 A LENGTH TYPED AND NOT CONFIRMED IS SETTLED WHEN THE FORM GOES DOWN: the line's form, 12 typed into the length's entry, `Close`: the length is 12 and no sentence is said; `0` typed, `Close`: the length stays 12 and ONE sentence says so; 34 typed, the command ended by Escape: the form is down and the length is 34 (down, the command, the length, sentences; down, the length, sentences, the sentence; down, no command, the length)" \
            $a {0 line 12 0 0 12 1 1 0 {} 34}
        begin user
        xschem wire ; click 0 0 ; f3
        at
        set sw [winfo screenwidth .] ; set sh [winfo screenheight .]
        dragged [expr {$sw - 30}] [expr {$sh - 30}]
        esc ; esc
        set kept {}
        catch {set kept [dict get $::command_options_place [winfo toplevel [xschem get top_path].drw]]}
        set a [list [up] [expr {[llength $kept] >= 2 && [lindex $kept 0] > $sw - 100 && [lindex $kept 1] > $sh - 100}]]
        xschem wire ; click 0 100 ; f3
        at
        for {set i 0} {$i < 20 && [winfo width .cmdopt] < 20} {incr i} { catch {update} ; after 50 }
        lappend a [up] [expr {[winfo rootx .cmdopt] >= 0 && [winfo rooty .cmdopt] >= 0 && [winfo rootx .cmdopt] + [winfo width .cmdopt] <= $sw && [winfo rooty .cmdopt] + [winfo height .cmdopt] <= $sh}]
        if {![lindex $a end]} { puts "note: the form at [winfo rootx .cmdopt],[winfo rooty .cmdopt] [winfo width .cmdopt]x[winfo height .cmdopt] on a screen ${sw}x$sh; kept {$kept}" }
        over
        check "F2390-D13 THE FORM COMES UP WHOLE INSIDE THE SCREEN: the wire's form dragged until only its corner shows at the screen's lower right, the wire ended (the place kept is out there); the next wire's form comes up whole inside the screen (down; the place kept is at the screen's edge; up; inside)" \
            $a {0 1 1 1}
        begin user
        xschem wire ; click 0 0 ; f3
        at
        for {set i 0} {$i < 20 && [winfo width .cmdopt] < 20} {incr i} { catch {update} ; after 50 }
        set top [winfo toplevel [xschem get top_path].drw]
        set right [expr {[winfo rootx $top] + [winfo width $top]}]
        set w0 [winfo width .cmdopt] ; set x0 [winfo rootx .cmdopt]
        set a [list [expr {$x0 + $w0 <= $right}]]
        esc ; esc
        xschem arc ; hover 0 0 ; f3
        at
        for {set i 0} {$i < 20 && [winfo width .cmdopt] < 20} {incr i} { catch {update} ; after 50 }
        lappend a [up] [expr {[winfo width .cmdopt] > $w0}] [expr {[winfo rootx .cmdopt] < $x0}] [expr {[winfo rootx .cmdopt] + [winfo width .cmdopt] <= $right}]
        if {![lindex $a end]} { puts "note: the wire's form at $x0, $w0 wide; the arc's at [winfo rootx .cmdopt], [winfo width .cmdopt] wide; the window's right edge $right" }
        over
        check "F2390-D14 A WIDER FORM THAT COMES UP WHERE A NARROWER ONE STOOD STAYS INSIDE ITS WINDOW: the wire's form at its first place, inside the main window's right edge; the wire ended; the arc's form, which is wider, comes up further left and ends inside that edge too (the wire's form inside; the arc's form up; wider; further left; inside)" \
            $a {1 1 1 1 1}
        # the form's own width once it is mapped, and the right edge of the window it serves
        proc fwidth {} { for {set i 0} {$i < 20 && [winfo width .cmdopt] < 20} {incr i} { catch {update} ; after 50 } ; winfo width .cmdopt }
        proc wright {} { set top [winfo toplevel [xschem get top_path].drw] ; expr {[winfo rootx $top] + [winfo width $top]} }
        # room to the right of the main window: the next rows put the form at and across its right
        # edge, and a window that ends at the screen's edge leaves none (the form is kept whole
        # inside the screen); such a window is put at the screen's left
        proc room {} {
            set most [expr {[winfo screenwidth .] - 140}]
            if {[wright] <= $most} { return }
            wm geometry . +0+0
            for {set i 0} {$i < 40 && [wright] > $most} {incr i} { catch {update} ; after 50 }
        }
        begin user
        room
        xschem wire ; click 0 0 ; f3
        at
        set w0 [fwidth] ; set right [wright]
        set p1 [dragged [expr {$right - $w0 - 4}] 300]
        esc ; esc
        set a [list [expr {[lindex $p1 0] + $w0 > $right - 8 && [lindex $p1 0] + $w0 <= $right + 4}]]
        xschem wire ; click 0 100 ; f3
        lappend a [up] [expr {[up] && [at] eq $p1}]
        over
        check "F2390-D15 A FORM THAT IS NO WIDER STAYS WHERE IT STOOD, also close to its window's edge: the wire's form dragged until it ends 4 pixels inside the main window's right edge, the wire ended; the next wire's form comes up at that place (it stood within 8 pixels of the edge; up; at the place)" \
            $a {1 1 1}
        begin user
        room
        xschem wire ; click 0 0 ; f3
        at
        set w0 [fwidth] ; set right [wright]
        set p1 [dragged [expr {min($right - $w0 + 20, [winfo screenwidth .] - 340)}] 300]
        esc ; esc
        set a [list [expr {[lindex $p1 0] + $w0 > $right}]]
        xschem arc ; hover 0 0 ; f3
        lappend a [up] [expr {[up] && [at] eq $p1}] [expr {[up] && [fwidth] > $w0}]
        over
        check "F2390-D16 A WIDER FORM IS NOT MOVED WHERE THE ONE BEFORE REACHED PAST THE WINDOW'S EDGE: the wire's form dragged across the main window's right edge, the wire ended; the arc's form comes up at that place (the wire's form reached past the edge; up; at the place; wider)" \
            $a {1 1 1 1}
        # the main window made too narrow for the wider form, and given its own size back after
        begin user
        wm geometry . 300x[winfo height .]
        for {set i 0} {$i < 40 && [winfo width .] > 300} {incr i} { catch {update} ; after 50 }
        xschem wire ; click 0 0 ; f3
        at
        set w0 [fwidth] ; set right [wright]
        set p1 [dragged [expr {$right - $w0 - 30}] 300]
        esc ; esc
        set a [list [expr {[winfo width .] <= 300}] [expr {[lindex $p1 0] + $w0 <= $right}]]
        xschem arc ; hover 0 0 ; f3
        lappend a [up] [expr {[up] && [at] eq $p1}] [expr {[up] && [fwidth] > $w0}]
        over
        wm geometry . {}
        set h0 -1
        for {set i 0} {$i < 40 && ([winfo width .] <= 300 || [winfo height .] != $h0)} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
        check "F2390-D17 A WIDER FORM IS NOT MOVED WHERE ITS WINDOW IS TOO NARROW FOR IT: the main window made 300 pixels wide, the wire's form inside its right edge, the wire ended; the arc's form, wider than the window, comes up at that place (the window is narrow; the wire's form inside the edge; up; at the place; wider)" \
            $a {1 1 1 1 1}
    }
}

# ── remembered ───────────────────────────────────────────────────────────────────────────
group R {
    begin user
    set r0 [recs]
    xschem wire ; click 0 0
    if {$GUI} { f3 ; .cmdopt.f.thick invoke } else { command_option wire thick 1 }
    click 100 0 ; esc ; esc
    set a [list [up] [active]]
    xschem wire ; click 0 100
    lappend a [up]
    click 100 100
    if {$GUI} { f3 ; lappend a [.cmdopt.f.thick instate selected] } else { lappend a 1 }
    over
    lappend a [gained $r0]
    check "F2390-R1 REMEMBERED FOR THE SESSION: `Thick` set, the command ended, the command started again: no form comes up, the wire drawn then is thick, and F3 shows the tick" \
        $a {0 {} 0 1 {{N 0 0 100 0 {bus=true}} {N 0 100 100 100 {bus=true}}}}
    set c [child plain]
    check "F2390-R2 A FRESH XSCHEM STARTS PLAIN, whatever this session has set (a child with no display: it ran; every option as shipped; no attribute for any command)" \
        [list [lindex $c 0] [expr {[lindex $c 1 0] eq "opts $OPTS0"}] [lrange [lindex $c 1] 1 end]] \
        {1 1 {{prop wire {}} {prop line {}} {prop rect {}} {prop arc {}} {prop circle {}} {prop polygon {}}}}
    plain
}

# ── F3 with nothing active, and in a move ────────────────────────────────────────────────
group N {
    foreach profile {stock user} {
        begin $profile
        xschem select wire 0
        xschem wire 0 400 100 400
        set r0 [recs] ; set s0 [xschem selection]
        xschem set_modify 0
        set ::TOLD {} ; hover 50 50
        f3
        set a [list [up] [active] [llength $::TOLD] [string match {*no command is active*then press F3*} [lindex $::TOLD 0]] [string match {Start a wire*F3*} [sline]]]
        lappend a [xschem get modified] [expr {[recs] eq $r0}] [expr {[xschem selection] eq $s0}]
        xschem undo
        lappend a [expr {[lsearch -exact [recs] {N 0 400 100 400 {}}] < 0}]
        xschem redo
        xschem unselect_all ; xschem select wire 0 ; set s0 [xschem selection]
        check "F2390-N1 ($profile) F3 WITH NO COMMAND ACTIVE: no form, ONE sentence in the Command window that names the cure, its short form in the window's status line; the sheet not marked changed, the sheet and the selection as they were, and the undo list too (one undo after F3 takes the wire made before it)" \
            $a {0 {} 1 1 1 0 1 1 1}
        hover 2050 2000
        key 109
        set m [active]
        set ::TOLD {}
        f3
        set a [list $m [up] [active] [llength $::TOLD] [string match {*a move is under way*no options form*} [lindex $::TOLD 0]] [string match {No options form here*} [sline]]]
        lappend a [expr {[xschem selection] eq $s0}]
        over
        lappend a [expr {[recs] eq $r0}]
        check "F2390-N2 ($profile) F3 IN A MOVE: no form, the move still under way with what it holds, ONE sentence that says a move has no options form; after Escape the sheet is as it was" \
            $a {move 0 move 1 1 1 1 1}
        xschem unselect_all
    }
}

if {$GUI} {
    # ── the forms that come up at once ───────────────────────────────────────────────────
    group P {
        begin user
        # (`l` and `p` are the key table's; `i` is Create Instance with the Cadence key file,
        # whose binding runs this command)
        foreach {row how form field what} {P1 {key 108} .addlabel .addlabel.f.ename {Add Wire Label} P2 {key 112} .addpin .addpin.f.ename {Add Pin} P3 {xschem create_instance} .ciform .ciform.f.elib {Create Instance}} {
            set n0 [xschem get instances]
            hover 50 50 ; {*}$how ; catch {update}
            set a [list [winfo exists $form]]
            if {[winfo exists $form]} {
                $field delete 0 end ; $field insert 0 abc
                lower $form ; raise . ; catch {update}
                # (the window manager restacks when it gets to it: waited for, both ways)
                for {set i 0} {$i < 40 && [lindex [wm stackorder .] end] eq $form} {incr i} { catch {update} ; after 50 }
                set under [expr {[lindex [wm stackorder .] end] ne $form}]
                set ::TOLD {}
                f3
                for {set i 0} {$i < 40 && [lindex [wm stackorder .] end] ne $form} {incr i} { catch {update} ; after 50 }
                lappend a $under [expr {[lindex [wm stackorder .] end] eq $form}] [$field get] [up] [llength $::TOLD] [expr {[xschem get instances] - $n0}]
                catch {destroy $form} ; catch {update}
            }
            over
            check "F2390-$row F3 WITH `$what` UP: the form, put under the main window, comes to the front; what was typed in it is still there; no options form, no sentence, nothing placed (the form came up; it was under; it is in front; its field; an options form; sentences; instances gained)" \
                $a {1 1 1 abc 0 0 0}
        }
    }

    # ── two windows, two tabs ────────────────────────────────────────────────────────────
    # (which window the pointer picks is not what these rows are about: the pointer rests
    # wherever the display left it, and a second window that comes up under it would become the
    # current one in the middle of a row)
    group W {
        set TAB0 $::tabbed_interface
        set MFF0 $::mouse_follows_focus ; set ::mouse_follows_focus 0
        begin user
        set SHEET2 [file join $scratch sheet2.sch]
        wfile $SHEET2 $HEAD
        # two tabs
        xschem wire ; click 0 0 ; f3
        set a [list [up] [lindex $::command_options_served 0]]
        xschem new_schematic create {} $SHEET2 ; catch {update}
        set t2 [xschem get current_win_path]
        xschem zoom_box -300 -300 700 500
        hover 40 40
        lappend a [expr {$t2 ne {.drw}}] [up] [lindex $::command_options_served 0]
        xschem line ; click 0 100 ; f3
        lappend a [up] [expr {[up] ? [wm title .cmdopt] : {}}] [expr {[lindex $::command_options_served 0] eq $t2}]
        over ; hover 60 60
        lappend a [up]
        xschem set_modify 0
        xschem new_schematic destroy $t2 {} ; catch {update}
        hover 40 40
        lappend a [xschem get current_win_path] [active]
        over
        check "F2390-W1 TWO TABS: the wire's form of the first tab stays the first tab's while the second tab is in front; F3 in the second tab, with a line begun there, brings the LINE's form for that tab; it comes down when that line ends (form up; whose; a second tab was made; the form still up there; still the first tab's; F3: up; its title; the second tab's; down after Escape; back in the first tab; the wire there still in hand)" \
            $a {1 .drw 1 1 .drw 1 {Line options} 1 0 .drw wire}
        # two windows
        set ::tabbed_interface 0 ; setup_tabbed_interface
        begin user
        # (the form of the main window, dragged to a place of its own first)
        xschem wire ; click 0 0 ; f3
        at
        set pmain [dragged 30 30]
        over
        xschem new_schematic create {} $SHEET2 ; catch {update}
        set w2 [xschem get current_win_path]
        if {$w2 eq {.drw} || $w2 eq {}} {
            puts "skip: F2390-W2 F2390-W3 -- no second window was made here ($w2)"
        } else {
            set ::CV $w2
            xschem zoom_box -300 -300 700 500
            xschem wire ; click 0 0 ; f3
            set a [list [up] [expr {[lindex $::command_options_served 0] eq $w2}] [expr {[up] ? [wm transient .cmdopt] : {}}]]
            check "F2390-W2 A SECOND WINDOW: F3 typed there with a wire begun there brings the form for THAT window, and the form stays above it (up; it serves the second window; the window it is tied to)" \
                $a [list 1 1 [winfo toplevel $w2]]
            # where it stands: the upper right corner of that window's drawing area (its frame's
            # corner is the place asked for; the frame's own border and title lie between)
            set p2 [at]
            set wx [expr {[winfo rootx $w2] + [winfo width $w2] - [winfo reqwidth .cmdopt] - 24}]
            set wy [expr {[winfo rooty $w2] + 24}]
            set near [expr {abs([lindex $p2 0] - $wx) <= 40 && abs([lindex $p2 1] - $wy) <= 60}]
            set far [expr {abs([lindex $p2 0] - [lindex $pmain 0]) > 100 || abs([lindex $p2 1] - [lindex $pmain 1]) > 100}]
            if {!$near} { puts "note: the form at $p2, the second window's corner asks $wx $wy, the main window's form stood at $pmain" }
            check "F2390-W4 IN A WINDOW WHERE THE FORM NEVER STOOD IT COMES UP OVER THAT WINDOW: the main window's form was dragged to a place of its own; the form of the second window stands at the upper right corner of the second window's drawing area, not there (at that window's corner; away from the main window's place)" \
                [list $near $far] {1 1}
            set ::CV .drw
            xschem new_schematic switch .drw {} 0 ; catch {update}
            hover 40 40
            set a [list [up]]
            # a corner style picked in the form while the OTHER window is the current one
            set ::TOLD {}
            set was $::command_options_corner
            .cmdopt.f.c1 invoke
            lappend a [llength $::TOLD] [string match {*corner style was not changed*Move the pointer into the window of the wire*} [lindex $::TOLD 0]] [expr {$::command_options_corner eq $was}]
            # (the pick hands the keyboard to the window of the wire; the main window is made the
            # current one again for the key that follows)
            catch {update}
            xschem new_schematic switch .drw {} 0 ; catch {update}
            hover 40 40
            set ::TOLD {}
            f3
            lappend a [up] [llength $::TOLD]
            xschem new_schematic switch $w2 {} 0 ; catch {update}
            xschem set_modify 0 ; catch {xschem abort_operation}
            xschem new_schematic destroy $w2 {} ; catch {update}
            hover 60 60
            lappend a [up] [xschem get current_win_path]
            check "F2390-W3 THE OTHER WINDOW, THEN THE WINDOW CLOSED: with the main window current the second window's form stays up; a corner style picked in it then is not set, ONE sentence says to go to the window of the wire, and the form shows the style as it was; F3 in the main window with nothing active says its sentence and leaves that form; the second window closed, the form is down at the next move of the pointer on a sheet (up; sentences at the pick; the sentence; the style shown; up after F3; sentences at F3; down after the close; the current window)" \
                $a {1 1 1 1 1 1 0 .drw}
        }
        set ::CV .drw
        set ::tabbed_interface $TAB0 ; setup_tabbed_interface
        set ::mouse_follows_focus $MFF0
        catch {file delete $SHEET2}
    }
    # red or green, the rows after these start from the main window with the settings as they were
    set ::CV .drw
    catch {set ::mouse_follows_focus $MFF0}
}

# ── the session log ──────────────────────────────────────────────────────────────────────
if {!$LOG} {
    puts "skip: F2390-L1 F2390-L2 F2390-L3 -- the session log's rows need the action log (run_suites.sh --logdir)"
} else {
    group L {
        begin user
        set n0 [logsize]
        hover 50 50 ; f3
        xschem wire ; click 0 0
        if {$GUI} { f3 ; .cmdopt.b.close invoke ; f3 }
        esc ; esc
        check "F2390-L1 A FORM THAT ONLY COMES AND GOES, AND F3 WITH NOTHING ACTIVE, WRITE NO LINE (F3 idle; a wire begun; F3, Close, F3; Escape)" [loggained $n0] {}
        begin user
        set r0 [recs]
        set n0 [logsize]
        # by the form where there is a display, by the form's own procs where there is none
        proc pick {cmd opt val} {
            if {$::GUI} {
                f3
                switch -- $opt {
                    thick - dashed { .cmdopt.f.$opt invoke }
                    fill { .cmdopt.f.[dict get {false f1 true f1 full f2} $val] invoke }
                    dash { .cmdopt.f.dash delete 0 end ; .cmdopt.f.dash insert 0 $val ; command_options_dash_leave }
                    corner { .cmdopt.f.[dict get {auto ca 0 c0 1 c1 2 c2} $val] invoke }
                }
            } else {
                set ::command_options_cmd $cmd
                switch -- $opt {
                    dash { command_option $cmd dash $val ; xschem log_action [list command_option $cmd dash $val] }
                    corner { set ::command_options_served [concat [command_options_window] .drw] ; set ::command_options_corner $val ; command_options_corner ; set ::command_options_served {} }
                    default { command_option $cmd $opt $val ; command_options_pick $opt }
                }
                set ::command_options_cmd {}
            }
        }
        xschem wire ; click 0 0 ; pick wire thick 1 ; pick wire corner 2 ; click 100 60 ; over
        xschem line ; click 0 100 ; pick line dashed 1 ; pick line dash 7 ; click 100 100 ; over
        xschem rect ; hover 0 200 ; pick rect fill full ; click 0 200 ; click 100 260 ; over
        xschem circle ; hover 0 300 ; pick circle thick 1 ; click 0 300 ; click 100 300 ; click 50 350 ; over
        xschem polygon ; hover 0 400 ; pick polygon dashed 1 ; click 0 400 ; click 100 400 ; click 100 460 ; key 65293 ; over
        set lines [loggained $n0]
        set sess [recs]
        set want {
            {command_option wire thick 1}
            {xschem set orthogonal_wiring 0}
            {xschem set manhattan_lines 2}
            {xschem wire 0 0 0 60 -1 {bus=true}}
            {xschem wire 0 60 100 60 -1 {bus=true}}
            {command_option line dashed 1}
            {command_option line dash 7}
            {xschem line 0 100 100 100 -1 {dash=7}}
            {command_option rect fill full}
            {xschem rect 0 200 100 260 -1 {fill=full}}
            {command_option arc thick 1}
            {command_option polygon dashed 1}
            {xschem polygon 0 400 100 400 100 460 0 400 {dash=5}}
        }
        set want [lrange $want 0 end]
        set got {} ; foreach l $lines { if {![string match {xschem arc *} $l]} { lappend got $l } }
        set arc {} ; foreach l $lines { if {[string match {xschem arc *} $l]} { lappend arc $l } }
        check "F2390-L2 THE LINES OF A SESSION: each option set in the form is one line that sets it again, the corner style writes the engine's two lines, and the line of each object carries its attributes (the lines but the circle's; the circle's line ends with its layer and its attribute)" \
            [list $got [llength $arc] [regexp { 360 4 \{bus=true\}$} [lindex $arc 0]]] [list $want 1 1]
        if {![regexp { 360 4 \{bus=true\}$} [lindex $arc 0]]} { puts "note: the circle's line {$arc}" }
        set opts [f_opts]
        set ml [list [xschem get manhattan_lines] $::orthogonal_wiring]
        # the log given again in a fresh xschem, on the sheet as it was written
        set CS [file join $scratch child.sch] ; wfile $CS $HEAD
        set LF [file join $scratch lines.log] ; wfile $LF [join $lines \n]
        set c [child replay T2390_SHEET $CS T2390_LINES $LF]
        file delete $CS $LF
        set o [lindex $c 1]
        check "F2390-L3 THE LOG GIVEN AGAIN IN A FRESH XSCHEM (no display) DRAWS THE SAME OBJECTS WITH THE SAME ATTRIBUTES and ends with the options and the corner style the session ended with (it ran and the replay was clean; the saved objects; the options; the corner style; nothing left under way)" \
            [list [lindex $c 0] [lindex $o 0] [lindex $o 4] [expr {[lindex $o 1] eq "opts $opts"}] [lindex $o 2] [lindex $o 3]] \
            [list 1 {replay 1} "recs $sess" 1 "ml $ml" {cmd {}}]
        plain
    }
}

if {$GUI} {
    # ── real keys, a real pointer ────────────────────────────────────────────────────────
    set RK [file join $here real_keys.py]
    set probe {} ; catch {exec python3 $RK $::env(DISPLAY) probe} probe
    set XT [string match {real_keys: ok*} $probe]
    if {!$XT} {
        puts "skip: F2390-K1 F2390-K2 F2390-K3 -- the rows with a real key and a real pointer need python3, the X server's XTEST and a display that is an Xvfb of this machine ([string range $probe 0 120])"
    } else {
        proc rk {args} { catch {exec python3 $::RK $::env(DISPLAY) run {*}$args} o ; return $o }
        proc settle {{n 8}} { for {set i 0} {$i < $n} {incr i} { catch {update} ; after 25 } }
        # the screen's pixel of a place of the sheet
        proc root {x y} { lassign [scr $x $y] sx sy ; list [expr {[winfo rootx .drw] + $sx}] [expr {[winfo rooty .drw] + $sy}] }
        proc rmove {x y} { lassign [root $x $y] px py ; rk m:[expr {$px + 6}],[expr {$py + 6}] m:$px,$py ; settle 4 }
        proc rclick {x y} { lassign [root $x $y] px py ; rk m:[expr {$px + 6}],[expr {$py + 6}] m:$px,$py w:60 b:1 ; settle }
        # a real click on a widget of the form; answers what lay under the pointer
        proc rwidget {w} {
            set px [expr {[winfo rootx $w] + 8}] ; set py [expr {[winfo rooty $w] + [winfo height $w] / 2}]
            for {set i 0} {$i < 40 && [winfo containing $px $py] ne $w} {incr i} { catch {raise [winfo toplevel $w]} ; catch {update} ; after 50 }
            set at [winfo containing $px $py]
            rk m:[expr {$px + 3}],[expr {$py + 1}] m:$px,$py w:80 b:1 ; settle
            return [expr {$at eq $w}]
        }
        # the keyboard in the sheet and the pointer over it, by a real motion
        proc k_begin {profile} {
            begin $profile
            raise . ; focus -force .drw ; catch {update}
            rmove 300 200
            test_keyboard_where .drw
        }
        proc waitfor {script {n 60}} { for {set i 0} {$i < $n} {incr i} { catch {update} ; if {[uplevel #0 $script]} { return 1 } ; after 50 } ; return 0 }
        group K {
            # the stock keys: `w` begins the wire at the pointer and the first click ends it, so
            # F3 comes while the one piece is on the pointer
            k_begin stock
            set r0 [recs]
            rmove 0 0
            rk t:w ; settle
            set had [active]
            rk k:F3
            set came [waitfor {winfo exists .cmdopt}]
            set kb [test_keyboard_where .drw]
            set hit [expr {$came ? [rwidget .cmdopt.f.thick] : 0}]
            set ticked [waitfor {expr {$::command_options(wire,thick) == 1}} 20]
            set still [active]
            # no click on the sheet "to come back": the pointer goes there and the click is the wire's
            rclick 100 0
            rmove 150 60
            set gone [waitfor {expr {![winfo exists .cmdopt]}} 40]
            check "F2390-K1 (stock) REAL KEYS, the stock settings: `w` (a wire begun at the pointer), F3: the form comes up and the keyboard is still in the sheet; a real click on `Thick` leaves the wire on the pointer; then, with no click on the sheet to come back, the next click puts the piece down THICK, the command is over as it is with these settings, and the form is down (the wire in hand; the form came; the keyboard after it came; the click met the tick; ticked; the wire still in hand; the piece; the form went; the command over)" \
                [list $had $came $kb $hit $ticked $still [gained $r0] $gone [active]] {wire 1 .drw 1 1 wire {{N 0 0 100 0 {bus=true}}} 1 {}}
            # the user's settings: a run of pieces, the tick between two of them, the second
            # piece in one line with the first
            k_begin user
            set r0 [recs]
            rmove 0 0
            rk t:w ; settle
            rclick 0 0
            rclick 100 0
            rk k:F3
            set came [waitfor {winfo exists .cmdopt}]
            set kb [test_keyboard_where .drw]
            set hit [expr {$came ? [rwidget .cmdopt.f.thick] : 0}]
            set ticked [waitfor {expr {$::command_options(wire,thick) == 1}} 20]
            rclick 200 0
            rmove 250 100
            # a key typed with no click on the sheet after the click in the form: Escape ends the run
            rk k:Escape ; settle
            set gone [waitfor {expr {![winfo exists .cmdopt]}} 40]
            rk k:Escape ; settle
            check "F2390-K1 (user) REAL KEYS, the user's settings: `w`, a click, a click (one piece down, the next on the pointer), F3: the form comes up and the keyboard is still in the sheet; a real click on `Thick`; then, with no click on the sheet to come back, the next click puts a THICK piece down IN ONE LINE WITH THE PLAIN ONE, which stays plain and stays a wire of its own; a real Escape ends the command and takes the form down (the form came; the keyboard after it came; the click met the tick; ticked; the pieces; the form went at Escape; the command over)" \
                [list $came $kb $hit $ticked [lrange [gained $r0] 0 1] $gone [active]] {1 .drw 1 1 {{N 0 0 100 0 {}} {N 100 0 200 0 {bus=true}}} 1 {}}
            k_begin user
            rmove 0 100
            rk t:w ; settle ; rclick 0 100
            rk k:F3
            set came [waitfor {winfo exists .cmdopt}]
            test_keyboard_where .drw
            set a [list $came $::command_options_corner]
            set hit [expr {$came ? [rwidget .cmdopt.f.c1] : 0}]
            waitfor {expr {$::command_options_corner eq {1}}} 20
            lappend a $hit $::command_options_corner $::orthogonal_wiring [xschem get manhattan_lines]
            set r0 [recs]
            rmove 60 160
            # the key that cycles the corner, typed with no click on the sheet after the click in the form
            rk k:space ; settle
            waitfor {expr {$::command_options_corner eq {2}}} 20
            lappend a $::command_options_corner [.cmdopt.f.c2 instate selected]
            rclick 100 160
            rk k:Escape ; settle ; rk k:Escape ; settle
            lappend a [gained $r0]
            check "F2390-K2 THE CORNER STYLE BOTH WAYS, real keys: the form shows `as the pointer goes` with the user's settings; a real click on `horizontal first` sets it for the window; the key Space, typed with no click on the sheet between, cycles the corner and the form follows (`vertical first`); the next piece goes vertical first (came; shown; the click met the choice; picked; orthogonal wiring; the engine's corner; after Space; the form's choice; the pieces)" \
                $a {1 auto 1 1 0 1 2 1 {{N 0 100 0 160 {}} {N 0 160 100 160 {}}}}
            k_begin user
            rmove 0 200
            rk t:L ; settle ; rclick 0 200
            rk k:F3
            set came [waitfor {winfo exists .cmdopt}]
            test_keyboard_where .drw
            set hit [expr {$came ? [rwidget .cmdopt.f.dash] : 0}]
            set in [test_keyboard_where .cmdopt.f.dash]
            rk t:12 k:Return ; settle
            set back [test_keyboard_where .drw]
            set r0 [recs]
            if {$came} { rwidget .cmdopt.f.dashed }
            rclick 100 200
            rk k:Escape ; settle ; rk k:Escape ; settle
            check "F2390-K3 THE LENGTH OF THE DASHES, real keys: a real click into the length's entry gives it the keyboard and marks the old length; `12` and Return typed there: the new length takes its place and the keyboard is back in the sheet; `Dashed` clicked; the next piece of the line is dashed at 12 (came; the click met the entry; the keyboard there; back in the sheet; the length; the line)" \
                [list $came $hit $in $back [command_option line dash] [gained $r0]] {1 1 .cmdopt.f.dash .drw 12 {{L 4 0 200 100 200 {dash=12}}}}
            # a run of wire pieces with `Thick` ticked in its middle, ended on a device's pin;
            # then the device moved with its wires by the key `m`
            k_begin user
            body "C {devices/lab_pin.sym} 0 0 0 0 {name=l1 lab=A}\nC {devices/res.sym} 300 30 0 0 {name=R1 value=1k}\nC {devices/lab_pin.sym} 300 60 0 0 {name=l2 lab=Z}"
            raise . ; focus -force .drw ; catch {update}
            rmove 0 0
            rk t:w ; settle
            rclick 0 0 ; rclick 150 0
            rk k:F3
            set came [waitfor {winfo exists .cmdopt}]
            test_keyboard_where .drw
            set hit [expr {$came ? [rwidget .cmdopt.f.thick] : 0}]
            waitfor {expr {$::command_options(wire,thick) == 1}} 20
            rclick 300 0
            rk k:Escape ; settle ; rk k:Escape ; settle
            set drawn [mine]
            rclick 300 30
            set picked [lindex [xschem selected_set] 0]
            rk t:m ; settle
            foreach x {310 320 330 340 350 360} { rmove $x 30 }
            rclick 360 30 ; settle 20
            rk k:Escape ; settle
            xschem unselect_all
            set moved [mine]
            rmove 100 200
            rk t:u ; settle 10
            set undone [mine]
            check "F2390-K4 THE ROAD, real keys: `w`, a click, a click, F3, a real click on `Thick`, a click on the resistor's pin, Escape; then a click on the resistor, `m`, the pointer 60 to the right, a click: the feed is still one straight run of a plain and a thick piece, now 60 longer, with no wire that is neither horizontal nor vertical, and ONE `u` takes the move back (the form came; the click met the tick; the pieces drawn; what the click picked; the pieces after the move; slanted wires; one undo gives the drawn sheet)" \
                [list $came $hit $drawn $picked [feed $moved] [slanted $moved] [expr {$undone eq $drawn}]] \
                {1 1 {{N 0 0 150 0 {}} {N 150 0 300 0 {bus=true}}} R1 {{N 0 0 150 0 {}} {N 150 0 360 0 {bus=true}}} {} 1}
            # the move again, and at once a second one of the same device, by the same keys
            rclick 300 30
            rk t:m ; settle
            foreach x {310 320 330 340 350 360} { rmove $x 30 }
            rclick 360 30 ; settle 20
            rk k:Escape ; settle
            xschem unselect_all
            set once [mine]
            rclick 360 30
            rk t:m ; settle
            foreach y {20 10 0 -10 -20} { rmove 360 $y }
            rclick 360 -20 ; settle 20
            rk k:Escape ; settle
            xschem unselect_all
            set twice [mine]
            set where {}
            catch { set fd [open $::SHEET] ; regexp -lineanchor {^C \{devices/res\.sym\} (\S+) (\S+) } [read $fd] -> wx wy ; close $fd ; set where [list $wx $wy] }
            set net {} ; catch {set net [dict get [rnets] P]}
            check "F2390-K8 THE NEXT MOVE AFTER THE ROAD'S MOVE, real keys: the resistor moved 60 to the right by `m` as before, then clicked again, `m`, the pointer 50 up, a click: the second move is made, no wire is slanted after either, the resistor's upper pin is still on the net of the feed (the first move as in the road; the second changed the sheet; where the resistor stands; slanted wires; the pin's net)" \
                [list [expr {$once eq $moved}] [expr {$twice ne $once}] $where [slanted [concat $once $twice]] $net] {1 1 {360 -20} {} A}
            plain
            # a length that is none, typed into the form
            k_begin user
            rmove 0 300
            rk t:L ; settle ; rclick 0 300
            rk k:F3
            set came [waitfor {winfo exists .cmdopt}]
            test_keyboard_where .drw
            set a [list $came]
            foreach {typed says} {0 {`0`} 100 {`100`} 1.5 {`1.5`} abc {`abc`} {} {an empty length}} {
                set hit [rwidget .cmdopt.f.dash]
                test_keyboard_where .cmdopt.f.dash
                waitfor {.cmdopt.f.dash selection present} 20
                set ::TOLD {}
                if {$typed eq {}} { rk k:Delete k:Return } else { rk t:$typed k:Return }
                settle
                set kb [test_keyboard_where .drw]
                set long "Command options: $says is no whole number from 1 to 99, so the dashes keep the length 5."
                set short "[string toupper [string index $says 0]][string range $says 1 end] is no whole number from 1 to 99: the dashes keep the length 5"
                lappend a [list $hit [llength $::TOLD] [expr {[lindex $::TOLD 0] eq $long}] [expr {[sline] eq $short}] [.cmdopt.f.dash get] [command_option line dash] $kb]
                if {[lindex $::TOLD 0] ne $long || [sline] ne $short} { puts "note: typed {$typed}: told {$::TOLD} status {[sline]}" }
            }
            check "F2390-K5 A LENGTH THAT IS NONE, TYPED INTO THE FORM, real keys: `0`, `100`, `1.5`, letters and nothing, each typed into the length's entry and Return: ONE sentence in the Command window that says what is taken and which length stays, its short form in the status line, the entry shows the length in use again, the length is as it was and the keyboard is back in the sheet (the form came; for each: the click met the entry; sentences; the sentence; the status line; the entry; the length; the keyboard)" \
                $a {1 {1 1 1 1 5 5 .drw} {1 1 1 1 5 5 .drw} {1 1 1 1 5 5 .drw} {1 1 1 1 5 5 .drw} {1 1 1 1 5 5 .drw}}
            set hit [rwidget .cmdopt.f.dash]
            test_keyboard_where .cmdopt.f.dash
            waitfor {.cmdopt.f.dash selection present} 20
            set ::TOLD {}
            rk t:77 ; settle
            set typed [.cmdopt.f.dash get]
            rk k:Escape ; settle
            set a [list $hit $typed [.cmdopt.f.dash get] [command_option line dash] [llength $::TOLD] [test_keyboard_where .drw] [up] [active]]
            rk k:Escape ; settle ; rk k:Escape ; settle
            check "F2390-K6 ESCAPE IN THE LENGTH'S ENTRY PUTS THE OLD LENGTH BACK AND TAKES NOTHING, real keys: `77` typed there, Escape: the entry shows 5 again, the length is 5, nothing is said, the keyboard is back in the sheet, and the form and the line command are still there (the click met the entry; typed; the entry after Escape; the length; sentences; the keyboard; the form; the command)" \
                $a {1 77 5 5 0 .drw 1 line}
            plain
            # a wire pulled with the button held: from a device's pin (pin selection on) it is a
            # piece of the wire command; from the free end of a wire it is that wire, longer
            proc rdrag {x1 y1 x2 y2} {
                lassign [root $x1 $y1] px py ; lassign [root $x2 $y2] qx qy
                rk m:[expr {$px + 6}],[expr {$py + 6}] m:$px,$py w:120 bd:1 ; settle
                for {set i 1} {$i <= 8} {incr i} { rk m:[expr {$px + ($qx - $px) * $i / 8}],[expr {$py + ($qy - $py) * $i / 8}] ; settle 3 }
                rk w:120 bu:1 ; settle 20
            }
            set EPS0 $::en_pin_select ; set ::en_pin_select 1
            k_begin user
            body "C {devices/res.sym} 300 30 0 0 {name=R1 value=1k}\nN 0 200 100 200 {}\nN 0 300 100 300 {bus=true}"
            command_option wire thick 1
            raise . ; focus -force .drw ; catch {update}
            rmove 500 100
            rdrag 300 0 300 -100
            set a [list [active] [llength [feed [mine]]]]
            rclick 300 -100
            rk k:Escape ; settle ; rk k:Escape ; settle
            xschem unselect_all
            lappend a [feed [mine]]
            rmove 500 100
            rk t:u ; settle 10
            lappend a [llength [feed [mine]]]
            rk t:U ; settle 10
            # the free end of the plain wire pulled 100 to the right with `Thick` set, then the
            # free end of the thick wire with it taken off
            rdrag 100 200 200 200
            rk k:Escape ; settle ; xschem unselect_all
            command_option wire thick 0
            rmove 500 100
            rdrag 100 300 200 300
            rk k:Escape ; settle ; xschem unselect_all
            set o {} ; foreach r [mine] { if {[lindex $r 2] > 0} { lappend o $r } }
            lappend a $o
            set ::en_pin_select $EPS0
            check "F2390-K7 A WIRE PULLED WITH THE BUTTON HELD, a real pointer, pin selection on, `Thick` set: pulled from a resistor's pin, the piece is on the pointer when the button is let go and the wire command is active; the click that puts it down stores it THICK, and one `u` takes it. The free end of a wire pulled the same way lengthens that wire, which keeps its own thickness: the plain one stays plain with `Thick` set, the thick one stays thick with it taken off (the command after the pull; pieces stored by the pull alone; the piece after the click; pieces after `u`; the two wires after their ends were pulled)" \
                $a {wire 0 {{N 300 -100 300 0 {bus=true}}} 0 {{N 0 200 200 200 {}} {N 0 300 200 300 {bus=true}}}}
            plain
        }
    }

    # ── the Cadence key file, in a child ─────────────────────────────────────────────────
    group Y {
        begin stock
        set CS [file join $scratch cad.sch] ; wfile $CS $HEAD
        set c [child cadence T2390_SHEET $CS T2390_REPO $repo]
        file delete $CS
        set o [lindex $c 1]
        check "F2390-Y1 THE CADENCE KEY FILE SOURCED (a child xschem on this display): the key table still holds F3's row, no binding of the drawing area takes the key before the table, `w` starts the wire with no form, F3 handed on by the drawing area's own binding brings `Wire options` up, and Escape twice takes it down (ran; the row; a Tk binding of F3; persistent_command, cadence_compat, tabs; after w; after F3; after Escape)" \
            [list [lindex $c 0] {*}$o] {1 {row {key 65472 0 canvas tools.command_options idle}} {tk {}} {set 1 1 1} {w {wire} 0} {f3 1 {Wire options}} {esc {} 0}}
    }
}

# ── the tables ───────────────────────────────────────────────────────────────────────────
group T {
    begin stock
    set row {} ; foreach l [xschem bindings dump] { if {[string match *65472* $l]} { lappend row [string trim $l] } }
    set pal {}
    foreach r $::action_table { if {[dict get $r id] eq {tools.command_options}} { set pal [list [dict get $r label] [dict get $r command] [dict get $r nolog]] } }
    check "F2390-T1 THE KEY TABLE AS SHIPPED HOLDS F3 FOR THE ACTION (one row, skipped while a dialog of another command waits), and the action table has its row: the Command palette's `Command options`, which writes no line of its own" \
        [list $row $pal] {{{key 65472 0 canvas tools.command_options idle}} {{Command options} command_options_form 1}}
    # a key file that moves the action to F4, then one that takes the key off (a child)
    set CS [file join $scratch keys.sch] ; wfile $CS $HEAD
    set K1 [file join $scratch keys1.csv] ; wfile $K1 "device,code,mods,ctx,action,idle\nkey,65472,0,canvas,-,\nkey,65473,0,canvas,tools.command_options,1"
    set K2 [file join $scratch keys2.csv] ; wfile $K2 "device,code,mods,ctx,action,idle\nkey,65473,0,canvas,-,"
    set c [child keys T2390_SHEET $CS T2390_KEYS $K1 T2390_KEYS2 $K2]
    file delete $CS $K1 $K2
    check "F2390-T2 THE SENTENCES NAME THE KEY THE KEY TABLE HOLDS FOR THE ACTION (a child xschem): as shipped it is F3; a key file moves the action to F4 and takes F3 off: F4 with nothing active says its one sentence with F4 in it, whole and short, F3 says nothing and changes no status line, F4 in a move names F4 too; a second key file takes the key off: F4 says nothing, and the Command palette's entry says the sentence with the palette's entry in the key's place" \
        [list [lindex $c 0] {*}[lindex $c 1]] [list 1 \
            {key0 F3} \
            {moved 2 F4} \
            {f4 1 {Command options (F4): no command is active. Start a wire, a line, a rectangle, an arc, a circle or a polygon, then press F4 for its options form.} {Start a wire, a line or a shape, then press F4 for its options}} \
            {f3 0 1} \
            {move {move} 1 {Command options (F4): a move is under way, and it has no options form. End it first; the options form is there for a wire, a line, a rectangle, an arc, a circle and a polygon.} {No options form here: F4 is for a wire, a line or a shape (a move is under way)}} \
            {off 1 {}} \
            {f4off 0 1} \
            {palette 1 {Command options: no command is active. Start a wire, a line, a rectangle, an arc, a circle or a polygon, then pick `Command options` in the Command palette for its options form.} {Start a wire, a line or a shape, then pick `Command options` in the Command palette for its options}}]
}

# ── the end ──────────────────────────────────────────────────────────────────────────────
begin stock
check "F2390-E1 nothing of the suite is left beside its sheet, and no options form is up" \
    [list [lsort [glob -nocomplain -directory $scratch -tails *]] [up]] {sheet.sch 0}
xschem set_modify 0
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
