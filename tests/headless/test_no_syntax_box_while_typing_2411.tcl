# test_no_syntax_box_while_typing_2411.tcl -- issue 2411 (doc/claude/issues/2411-*.md): no
# syntax box is raised while a name is being typed into a form.
#
# Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_no_syntax_box_while_typing_2411
#
# What a designer met: `RA[3..0]` typed into `Instance Name` of the Create Instance form
# raised the modal box `Syntax error in identifier expansion: RA[3.` in the middle of the
# name. The forms that put a thing in hand hand the name to the engine at every key, and the
# label parser raises its box for the first name it cannot read after a netlist run. The
# same in the Add Pin form, and in the Add Wire Label form for a name its own rule lets
# through (`2*` on the way to `2*A`). Now a form asks `xschem expandlabel_why` first: a name
# that cannot be read is not put in hand, the status line says so, no box.
#
# Rows (the suite's letter B and the issue's number):
#   B2411-J*  the question a form asks (`xschem expandlabel_why`): what it answers for names
#             the parser reads and for names it does not; every arm.
#   B2411-N*  the parser's own box is where it was (a display): the question raises none and
#             leaves the parser's one box per netlist run as it was, used or not; a netlist
#             run of a sheet that holds a name the parser cannot read still raises it.
#   B2411-C*  the Create Instance form, REAL keys, one key at a time, the tree's key file
#             sourced, a netlist run before each name: no box; what is in hand at each key;
#             the sentence; a real press in the sheet with a name that cannot be read and
#             with the name made whole; the parser's own reason.
#   B2411-P*  the Add Pin form, the same way.
#   B2411-L*  the Add Wire Label form, the same way; its own rule's sentence stays.
#
# Seen red on the code before: doc/claude/issues/2411-*.md, "How the rows were seen red".

set here [file normalize [file dirname [info script]]]
# a copy of this suite run from another folder finds the helpers of the tree whose xschem runs it
if {![file exists [file join $here scratch.tcl]]} { set here [file join [file dirname $::XSCHEM_SHAREDIR] tests headless] }
source [file join $here scratch.tcl]
set repo [file normalize [file join $here .. ..]]
set suite_name no_syntax_box_while_typing_2411
set scratch [test_scratch $suite_name]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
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
set ::autosave_backup 0
set no_recent_files 1
proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set TB [file join $scratch tb.sch]
wfile $TB "$head
N 0 -100 0 -30 {}
N 0 30 0 100 {}
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -100 0 0 {name=l1 lab=IN}
C {devices/lab_pin} 0 100 0 0 {name=l2 lab=0}"
# the same bench with a device whose name the parser cannot read
set TBAD [file join $scratch tbad.sch]
wfile $TBAD "$head
N 0 -100 0 -30 {}
N 0 30 0 100 {}
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/res} 200 0 0 0 {name=RB\[3.. value=1k}
C {devices/lab_pin} 0 -100 0 0 {name=l1 lab=IN}
C {devices/lab_pin} 0 100 0 0 {name=l2 lab=0}"
file mkdir [file join $scratch sim]
set RC [file join $repo src cadence_style_rc]

proc hand {} { expr {([xschem get ui_state] & 8192) != 0} }
proc pin_hand {} { expr {([xschem get ui_state] & 16384) != 0} }
proc devnames {} { set o {} ; for {set i 0} {$i < [xschem get instances]} {incr i} { lappend o [xschem getprop instance $i name] } ; return $o }
proc hand_name {} { if {![hand]} { return {} } ; return [xschem getprop instance [expr {[xschem get instances] - 1}] name] }
proc bench {{f {}}} {
    foreach w {.ciform .addpin .addlabel} { catch {destroy $w} }
    catch {xschem abort_operation} ; xschem set_modify 0 ; xschem clear force
    xschem load [expr {$f eq {} ? $::TB : $f}] ; xschem unselect_all ; xschem set_modify 0
}
# the question a form asks, where this xschem has it ({no such command} on the code before)
proc why {name} { if {[catch {xschem expandlabel_why $name} r]} { return {no such command} } ; return $r }

# every modal box of Tk that comes up is counted, its first line read, and answered: the poll
# runs in the event loop the box itself runs
set BOXES {}
proc box_poll {} {
    if {[llength [info commands winfo]]} {
        set todo [list .]
        while {[llength $todo]} {
            set w [lindex $todo 0] ; set todo [concat [lrange $todo 1 end] [winfo children $w]]
            if {[string match *__tk__messagebox $w] && [winfo viewable $w]} {
                set txt {} ; catch {set txt [$w.msg cget -text]}
                lappend ::BOXES [lindex [split $txt \n] 0]
                foreach b {ok yes cancel} { if {[winfo exists $w.$b]} { catch {$w.$b invoke} ; break } }
            }
        }
    }
    set ::box_timer [after 60 box_poll]
}
if {$GUI} { box_poll }

if {$GUI} {
    wm geometry . {}
    set h0 -1
    for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
    # the tree's Cadence key file, whole, as a start with --script reads it
    if {[catch {uplevel #0 [list source $RC]} rcerr]} { puts "FAIL: the key file could not be read -> $rcerr : FAIL" ; incr fail }
    catch {update}
} else {
    set ::XSCHEM_LIBRARY_DEFS [file join $repo xschem_libs_newsym library.defs]
    set ::library_registry_defs_only 1
    set ::XSCHEM_LIBRARY_PATH {}
}
set ::netlist_dir [file join $scratch sim]

# ── the question a form asks: every arm ─────────────────────────────────────────────────
group J {
    bench
    set a {} ; foreach n {R1 RA[3..0] RA[3:0] x1,x2 2*A A[6..0..2] {}} { lappend a [why $n] }
    check "B2411-J1 NAMES THE PARSER READS: the question answers nothing for R1, RA\[3..0\], RA\[3:0\], x1,x2, 2*A, A\[6..0..2\] and the empty name" \
        $a {{} {} {} {} {} {} {}}
    set a {} ; foreach n {RA[3. RA[3.. RA[3..0 RA[3: x1, 2* A.} { lappend a [why $n] }
    check "B2411-J2 NAMES ON THE WAY TO ONE THE PARSER READS: `syntax error` for RA\[3. RA\[3.. RA\[3..0 RA\[3: x1, 2* and A." \
        $a {{syntax error} {syntax error} {syntax error} {syntax error} {syntax error} {syntax error} {syntax error}}
    set s [why {A[3..0..0]}] ; set m [why {A[70000..0]}]
    check "B2411-J3 THE PARSER'S OWN REASON, where it has one: a step of zero says so and what to write; more names than the parser's bound says so (the first words of each answer)" \
        [list [string range $s 0 61] [string match {This would expand to more than * names. *} $m]] \
        [list {The step of a range, its third number, is zero or below here. } 1]
    set rc [catch {xschem expandlabel_why} r]
    check "B2411-J4 THE QUESTION WITH NO NAME answers nothing and raises nothing; the sheet is not modified by any of the questions" \
        [list $rc $r [xschem get modified]] {0 {} 0}
}

if {!$GUI} {
    puts "skip: B2411-N1 B2411-N2 B2411-N3 B2411-C1 B2411-C2 B2411-C3 B2411-C4 B2411-C5 B2411-P1 B2411-P2 B2411-L1 B2411-L2 -- the parser's box, the forms and real keys need a display"
} else {
    # ── the parser's own box is where it was ──
    group N {
        bench
        set ::BOXES {}
        catch {xschem netlist} ; catch {update}
        set b0 $::BOXES ; set ::BOXES {}
        set w1 [why {RB[3..}] ; catch {update}
        set b1 $::BOXES ; set ::BOXES {}
        catch {xschem expandlabel {RB[3..}} ; catch {update}
        set b2 $::BOXES ; set ::BOXES {}
        set w2 [why {RB[3..}] ; catch {xschem expandlabel {RB[3..}} ; catch {update}
        check "B2411-N1 THE QUESTION RAISES NO BOX AND LEAVES THE PARSER'S ONE BOX AS IT WAS: after a netlist run of a sound sheet (no box) the question about RB\[3.. answers `syntax error` with no box; the parser asked the old way then raises its box, once; asked about again and the old way again: no second box" \
            [list $b0 $w1 $b1 $b2 $w2 $::BOXES] [list {} {syntax error} {} {{Syntax error in identifier expansion: RB[3..}} {syntax error} {}]
        bench $TBAD
        set ::BOXES {}
        catch {xschem netlist} ; catch {update}
        check "B2411-N2 A NETLIST RUN STILL RAISES ITS BOX for a name on the sheet that cannot be read: one box, and it names the device RB\[3.." \
            $::BOXES [list {Syntax error in identifier expansion: RB[3..}]
        bench
        set ::BOXES {}
        catch {xschem netlist} ; catch {update}
        check "B2411-N3 The same run of the bench with every name sound raises none (the box of the row before is the name's)" $::BOXES {}
    }

    set RK [file join $here real_keys.py]
    set probe {} ; catch {exec python3 $RK $::env(DISPLAY) probe} probe
    set XT [string match {real_keys: ok*} $probe]
    proc settle {{n 8}} { for {set i 0} {$i < $n} {incr i} { catch {update} ; after 30 } }
    proc until {script {ms 3000}} {
        set t0 [clock milliseconds]
        while {[clock milliseconds] - $t0 < $ms} { catch {update} ; if {[uplevel #0 $script]} { return 1 } ; after 25 }
        return 0
    }
    # real keys and a real pointer, with the event loop running meanwhile (a box can come up)
    proc rk {args} {
        set ::rk_done 0 ; set ::rk_out {}
        set fd [open "|[concat [list python3 $::RK $::env(DISPLAY) run] $args] 2>@1" r]
        fconfigure $fd -blocking 0
        fileevent $fd readable [list apply {{fd} { append ::rk_out [read $fd] ; if {[eof $fd]} { catch {close $fd} ; set ::rk_done 1 } }} $fd]
        set t [after 20000 {set ::rk_done 2}]
        vwait ::rk_done ; after cancel $t
        update ; after 120 ; update
        return [expr {$::rk_done == 1 && [string match {real_keys: ran*} [string trim $::rk_out]]}]
    }
    proc centre {w} { list [expr {[winfo rootx $w] + [winfo width $w] / 2}] [expr {[winfo rooty $w] + [winfo height $w] / 2}] }
    proc into {cv {dx 0} {dy 0}} {
        raise [winfo toplevel $cv] ; settle 3
        lassign [centre $cv] x y ; incr x $dx ; incr y $dy
        rk m:[expr {$x + 9}],[expr {$y + 7}] m:$x,$y w:120 ; settle 4
        until [list expr "\[focus\] eq {$cv}"] 1500
        if {[focus] ne $cv} { focus -force $cv ; settle 4 }
    }
    # one character as an item of real_keys.py (a comma and a star have no entry in its table)
    proc keyitem {ch} { switch -exact -- $ch { , { return k:comma } * { return k:Shift_L+8 } default { return t:$ch } } }
    # a netlist run gives the parser its one box back, as a designer's netlist does
    proc box_back {} { catch {xschem netlist} ; settle 3 ; set ::BOXES {} }
    # the keyboard into an entry by a real press on it; the text one real key at a time. After
    # each key `read` is carried out and its answer kept. Answers {the boxes that came up, the
    # answers of `read`}.
    proc typed {e text read {clear 1}} {
        raise [winfo toplevel $e] ; settle 3
        lassign [centre $e] x y
        rk m:[expr {$x + 9}],[expr {$y + 3}] m:$x,$y w:100 bd:1 w:60 bu:1 w:200 ; settle 5
        until [list expr "\[focus\] eq {$e}"] 1500
        if {[focus] ne $e} { focus -force $e ; settle 4 }
        if {$clear} { $e delete 0 end ; settle 2 }
        $e icursor end
        set ::BOXES {} ; set steps {}
        foreach ch [split $text {}] {
            rk [keyitem $ch] w:90 ; settle 6
            lappend steps [uplevel #0 $read]
        }
        return [list $::BOXES $steps]
    }
    proc st {ns} { set s {} ; catch {set s [.$ns.status cget -text]} ; return $s }

    if {!$XT} {
        puts "skip: B2411-C1 B2411-C2 B2411-C3 B2411-C4 B2411-C5 B2411-P1 B2411-P2 B2411-L1 B2411-L2 -- real keys need XTEST on an Xvfb of this machine and python3 ($probe)"
    } else {
        # ── the Create Instance form ──
        group C {
            bench ; xschem zoom_full ; settle 4
            into .drw
            rk k:i w:300 ; until {expr {[winfo exists .ciform] && [winfo ismapped .ciform]}} 4000 ; settle 10
            ciform::set_fields {devices res symbol} ; ciform::arm ; settle 6
            set E .ciform.f.einstname
            set nb {} ; set got {} ; set end {}
            foreach nm {R1 RA[3..0] RA[3:0] x1,x2} {
                box_back
                lassign [typed $E $nm {list [hand] [hand_name]}] b steps
                lappend nb [llength $b] ; lappend got $steps ; lappend end [list [$E get] [st ciform]]
            }
            check "B2411-C1 NO BOX WHILE A NAME IS TYPED INTO Instance Name (real keys, one at a time, a netlist run before each name): R1, RA\[3..0\], RA\[3:0\], x1,x2 (the boxes that came up for each)" \
                $nb {0 0 0 0}
            set placing "placing devices/res (symbol) — click the canvas to place; Esc to finish"
            check "B2411-C2 AT THE END OF EACH NAME THE FIELD HOLDS IT WHOLE AND THE FORM SAYS IT IS PLACING, as before" \
                $end [list [list R1 $placing] [list {RA[3..0]} $placing] [list {RA[3:0]} $placing] [list x1,x2 $placing]]
            check "B2411-C3 WHAT IS IN HAND AFTER EACH KEY ({in hand, its name}): the symbol under the name typed so far at every key where the parser reads the name, as before; nothing in hand at the keys where it does not (RA\[3. RA\[3.. RA\[3..0; RA\[3: RA\[3:0; x1,)" \
                $got [list \
                    {{1 R} {1 R1}} \
                    {{1 R} {1 RA} {1 {RA[}} {1 {RA[3}} {0 {}} {0 {}} {0 {}} {1 {RA[3..0]}}} \
                    {{1 R} {1 RA} {1 {RA[}} {1 {RA[3}} {0 {}} {0 {}} {1 {RA[3:0]}}} \
                    {{1 x} {1 x1} {0 {}} {1 x1,x} {1 x1,x2}}]
            # a name that cannot be read in the field, and a real press in the sheet
            box_back
            lassign [typed $E {RA[3..} {list [hand] [st ciform]}] b steps
            set d0 [devnames]
            into .drw 150 90
            rk bd:1 w:60 bu:1 w:300 ; settle 10
            set a [list [llength $b] [lindex $steps end] [expr {[devnames] eq $d0}] [hand] [st ciform] $::BOXES]
            lassign [typed $E {0]} {list [hand] [hand_name]} 0] b2 steps2
            into .drw 150 90
            rk bd:1 w:60 bu:1 w:300 ; settle 10
            set new {} ; foreach n [devnames] { if {$n ni $d0} { lappend new $n } }
            check "B2411-C4 THE NAME IS JUDGED WHERE THE FORM IS ASKED TO PLACE (a real press in the sheet): with RA\[3.. in the field nothing is in hand and the status line says the sentence; the press puts nothing down, the sentence stands, no box. The name made whole (0\] typed) is in hand again; the press puts RA\[3..0\] down and the next one is in hand" \
                [list $a [llength $b2] [lindex $steps2 end] [lindex $new 0] [hand] [llength $new]] \
                [list [list 0 [list 0 {'RA[3..' has a syntax error -- fix it to place}] 1 0 {'RA[3..' has a syntax error -- fix it to place} {}] 0 {1 {RA[3..0]}} {RA[3..0]} 1 2]
            catch {xschem abort_operation} ; bench ; settle 4
            into .drw
            rk k:i w:300 ; until {expr {[winfo exists .ciform] && [winfo ismapped .ciform]}} 4000 ; settle 10
            ciform::set_fields {devices res symbol} ; ciform::arm ; settle 6
            box_back
            lassign [typed $E {A[3..0..0]} {list [hand] [st ciform]}] b steps
            check "B2411-C5 THE PARSER'S OWN REASON STANDS BEHIND THE SENTENCE: A\[3..0..0\] typed whole: no box, nothing in hand, and the status line says the sentence, then the first sentence of the reason (a step of zero or below)" \
                [list [llength $b] [lindex $steps end 0] [lindex $steps end 1]] \
                [list 0 0 {'A[3..0..0]' has a syntax error -- fix it to place: The step of a range, its third number, is zero or below here.}]
            catch {destroy .ciform} ; catch {xschem abort_operation} ; settle 4
        }
        # ── the Add Pin form ──
        group P {
            bench ; xschem zoom_full ; settle 4
            into .drw
            catch {addpin::open} ; until {expr {[winfo exists .addpin] && [winfo ismapped .addpin]}} 3000 ; settle 8
            set E .addpin.f.ename
            set nb {} ; set got {}
            foreach nm {RA[3..0] RA[3:0] x1,x2 2*A} {
                box_back
                lassign [typed $E $nm {list [pin_hand] [st addpin]}] b steps
                lappend nb [llength $b]
                set row {} ; foreach s $steps { lappend row [lindex $s 0] }
                lappend got [list $row [lindex $steps end 1]]
            }
            check "B2411-P1 NO BOX WHILE A NAME IS TYPED INTO Pin Name (real keys, one at a time, a netlist run before each name): RA\[3..0\], RA\[3:0\], x1,x2, 2*A (the boxes that came up for each)" \
                $nb {0 0 0 0}
            set tail { (inout) -- click to place; Ctrl+MMB cycles type; Esc finishes}
            check "B2411-P2 THE PIN IN HAND AFTER EACH KEY, and what the form says at the end: in hand at every key where the parser reads the name, as before, nothing in hand where it does not; at the end the pin is in hand under the whole name" \
                $got [list \
                    [list {1 1 1 1 0 0 0 1} "placing 'RA\[3..0\]'$tail"] \
                    [list {1 1 1 1 0 0 1} "placing 'RA\[3:0\]'$tail"] \
                    [list {1 1 0 1 1} "placing 'x1,x2'$tail"] \
                    [list {1 0 1} "placing '2*A'$tail"]]
            catch {destroy .addpin} ; catch {xschem abort_operation} ; settle 4
        }
        # ── the Add Wire Label form ──
        group L {
            bench ; xschem zoom_full ; settle 4
            into .drw
            catch {addlabel::open} ; until {expr {[winfo exists .addlabel] && [winfo ismapped .addlabel]}} 3000 ; settle 8
            set E .addlabel.f.ename
            set nb {} ; set got {}
            foreach nm {2*A A.B} {
                box_back
                lassign [typed $E $nm {list [pin_hand] [st addlabel]}] b steps
                lappend nb [llength $b] ; lappend got $steps
            }
            set tail { -- click ON a wire or pin to drop; Esc finishes}
            check "B2411-L1 NO BOX WHILE A NAME IS TYPED INTO Label Name (real keys, a netlist run before each name), for names the form's own rule lets through: 2*A, A.B (the boxes for each; after each key {in hand, the status line})" \
                [list $nb $got] [list {0 0} [list \
                    [list [list 1 "placing '2'$tail"] [list 0 {'2*' has a syntax error -- fix it to place}] [list 1 "placing '2*A'$tail"]] \
                    [list [list 1 "placing 'A'$tail"] [list 0 {'A.' has a syntax error -- fix it to place}] [list 1 "placing 'A.B'$tail"]]]]
            box_back
            lassign [typed $E {RA[3..0]} {list [pin_hand] [st addlabel]}] b steps
            check "B2411-L2 THE FORM'S OWN RULE OF NAMES SAYS WHAT IT SAID: RA\[3..0\] typed whole is refused in the status line with the form's own words, nothing in hand, no box" \
                [list [llength $b] [lindex $steps end]] [list 0 [list 0 {'RA[3..0]' has a syntax error -- fix it to place (use [] or <> for buses)}]]
            catch {destroy .addlabel} ; catch {xschem abort_operation} ; settle 4
        }
    }
}

catch {after cancel $::box_timer}
foreach w {.ciform .addpin .addlabel} { catch {destroy $w} }
catch {xschem abort_operation}
xschem set_modify 0
xschem clear force
if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
