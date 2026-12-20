# test_wave_relayout_waits_2362.tcl -- issue 2362: A WAVEFORMS WINDOW'S RE-FIT THAT MEETS A
# BUSY SCHEMATIC WINDOW IS OWED, AND A HAND PAYS IT.
#
# A Waveforms window re-fits its plot by itself after its size changed (its <Configure>
# asks wviewer::on_configure for one call of wviewer::configure_apply). That call needs the
# editor's context, and the editor gives none away while the window that is current is busy
# (a question such as `Ask Save` waits in it). The call then raised out of a timer:
# `wviewer: cannot switch to the viewer window (context busy)` in Tk's error box. Now the
# window is noted as owing its re-fit, nothing runs by itself after the question is
# answered, and the re-fit is made at the window's next resize or when the pointer comes
# onto the window (wviewer::refit_pay).
#
# What the rows hold:
#   F  the question "would the editor give the context now" (wviewer::ctx_free): its
#      answers, and that asking it leaves the current window and its busy count as they were;
#   R  a log with a question in its MIDDLE, the Waveforms window resized while the box is
#      up, the answer by a real click, then six times a new window and a wire, and a save:
#      each line lands in the window it lands in with no Waveforms window resized;
#   A  the road of a replay that ends at the quit's question: no background error, the
#      window owes, nothing is paid by itself after Cancel, the pointer pays;
#   B  the road of a hand: the question up, the Waveforms window resized meanwhile;
#   N  nothing is paid by itself for five seconds after the answer;
#   P  the pointer that comes onto the window pays: one regeneration, the plot fits;
#   C  with nothing busy one resize is one regeneration at once, as before;
#   M  two resizes while the schematic window is busy are one debt; a pointer that comes
#      while it is still busy pays nothing; the next resize pays;
#   D  a window closed while it owes leaves no note and no error;
#   W  the payment asked through the plot's own binding while ANOTHER window is the
#      editor's current one and nothing is busy pays nothing and moves nothing; asked
#      again once the Waveforms window is current, it pays once;
#   K  a key in the plot pays; H  nothing is paid while a button is held;
#   S  THE SCREEN after the payment, on a designer's road (the real keys, the real
#      pointer, the corner dragged under `Ask Save`): the part of the window that the
#      drag gained shows the plot, read from the X server's picture of the window, after
#      the pointer paid, after a key paid and after a further resize paid; and on the
#      replay's road the whole canvas after the pointer paid; and for a window dragged
#      SMALLER the whole canvas with the size the engine draws for;
#   E  at its end the suite has left the test home and the X pointer as it found them.
#
# All but F and E need a display: each runs in a second xschem started here, with its own
# home and its own session log in the scratch folder, its own bench and a stand-in simulator (the fixtures
# of run_doors_fixture_2122.tcl and ase_state_lines_fixture_2257.tcl). A background error is
# recorded by the `bgerror` of that fixture, in the second xschem alone. The pointer is the
# X server's own (tests/headless/real_keys.py); where it cannot be driven the rows that
# need it print a `skip:` line. W, K and H give the plot's canvas its events with
# `event generate`, so that each comes in the state the row is about. No sheet of the tree
# is read or saved. A file named by WRW2362_FIRST is read by each second xschem before its
# role: a changed proc of the product to try the rows on, with the tree's file untouched.
#
#   tests/headless/run_suites.sh test_wave_relayout_waits_2362

set here [file dirname [file normalize [info script]]]
set repo [file dirname [file dirname $here]]
source [file join $here scratch.tcl]

# ───────────────────────────── THE SECOND XSCHEM ─────────────────────────────────────────
if {[info exists ::env(WRW2362_ROLE)] && $::env(WRW2362_ROLE) ne {}} {
  set role $::env(WRW2362_ROLE)
  catch {test_sim_registry_isolate}
  set ::T_SCRATCH wrw2362$role
  proc rep {s} { set f [::open $::env(WRW2362_OUT) a] ; puts $f $s ; ::close $f }
  if {[catch {
    source [file join $here run_doors_fixture_2122.tcl]
    source [file join $here ase_state_lines_fixture_2257.tcl]
    proc vtop {} { return [wviewer::window_for $::ukey] }
    proc vwp {} { return [dict get $::wviewer::windows $::ukey win_path] }
    ## 1 when the plot was last filled for the size the window's canvas has now
    proc fit {} {
      set wp [vwp]
      return [expr {[info exists ::wviewer::fillwh($::ukey)] &&
                    $::wviewer::fillwh($::ukey) eq [list [winfo width $wp] [winfo height $wp]]}]
    }
    ## the rows of the window's canvas under the box of its lowest strip (read without a
    ## switch of the editor's window: the sheet's numbers are the Waveforms window's only
    ## while it is the current one, else `unread`)
    proc band {} {
      set wp [vwp]
      if {[xschem get current_win_path] ne $wp} { return unread }
      set y2 [lindex [lindex [dict get $::wviewer::graphbb $wp] end] 3]
      return [expr {int(round([winfo height $wp] - ($y2 + [xschem get yorigin]) / [xschem get zoom]))}]
    }
    ## the calls of the re-layout that are asked for and not yet made
    proc waits {} {
      set n 0
      foreach id [after info] {
        if {![catch {after info $id} s] && [string match *wviewer::configure_apply* [lindex $s 0]]} { incr n }
      }
      return $n
    }
    ## 1 while the window is noted as owing a re-fit
    proc owed {} { return [info exists ::wviewer::refit_owed($::ukey)] }
    ## 1 when the editor's current window is the sheet's, 2 the Waveforms window's, else its path
    proc cur {} {
      set c [xschem get current_win_path]
      if {$c eq $::cv} { return 1 }
      if {$c eq [vwp]} { return 2 }
      return $c
    }
    ## the Waveforms window asked to be larger by dw, dh: the size asked for
    proc grow {dw dh} {
      set top [vtop]
      set wh [list [expr {[winfo width $top] + $dw}] [expr {[winfo height $top] + $dh}]]
      wm geometry $top [join $wh x]
      return $wh
    }
    proc sized {wh} { set top [vtop] ; return [expr {[list [winfo width $top] [winfo height $top]] eq $wh}] }
    ## the same, waited for until the window has that size (a bound), and a moment more for
    ## the re-layout the new size asks for
    proc grown {dw dh} {
      set ::want [grow $dw $dh]
      t_until {sized $::want} 15000
      t_settle 600
    }
    ## the X server's own pointer and keys
    set ::RK [file join $here real_keys.py]
    proc rk_ok {} { return [expr {![catch {exec python3 $::RK $::env(DISPLAY) probe}]}] }
    proc rk {args} { catch {exec python3 $::RK $::env(DISPLAY) run {*}$args} r ; t_settle 300 ; return $r }
    ## the pointer on no window of xschem; then onto the plot of the Waveforms window
    proc park {} { rk m:[expr {[winfo screenwidth .] - 4}],[expr {[winfo screenheight .] - 4}] w:200 }
    proc hand_in {} {
      set wp [vwp]
      set x [expr {[winfo rootx $wp] + 200}] ; set y [expr {[winfo rooty $wp] + 150}]
      rk m:$x,$y w:250 m:[expr {$x + 6}],$y w:200
    }
    ## regen: the regenerations the re-layout itself made (those of a load are not counted);
    ## refused: the times the editor was asked for the viewer's context and gave none
    set ::regen 0 ; set ::refused 0 ; set ::inrelayout 0
    proc ::tr_regen {args} { if {$::inrelayout} { incr ::regen } }
    proc ::tr_cfg_in {args} { set ::inrelayout 1 }
    proc ::tr_cfg_out {args} { set ::inrelayout 0 }
    proc ::tr_sw {cmd code result op} { if {$result eq {0}} { incr ::refused } }
    proc since {} {
      return "regen [expr {$::regen - $::r0}] refused [expr {$::refused - $::f0}] bg [expr {[llength $::BG] - $::b0}]"
    }
    proc mark0 {} { set ::r0 $::regen ; set ::f0 $::refused ; set ::b0 [llength $::BG] }
    if {[info exists ::env(WRW2362_FIRST)] && $::env(WRW2362_FIRST) ne {}} { source $::env(WRW2362_FIRST) }
    ## a state of the bench whose load opens the Waveforms window (its run directory holds
    ## the results of one run of the stand-in simulator), and a session launched on the bench
    s_windows
    set RDV [file join $scratch rd_viewer]
    file mkdir $RDV
    set STV [s_state ngspice_state65 $RDV 41]
    s_launch
    ase::session_update $ukey [ase::state_load $STV]
    if {[winfo exists $utop.tb.temp]} { $utop.tb.temp delete 0 end ; $utop.tb.temp insert 0 41 ; update }
    set ranv [s_run]
    ase::ui::viewer_snapshot $ukey
    set st [ase::session_state $ukey]
    rep "built run {$ranv} viewer-open [ase::state_get [ase::state_get $st viewer] open] pointer [rk_ok]"
    ase::state_save $STV $st
    s_close_all
    s_launch
    ## the windows apart: the sheet's upper left, the session's and the Command window under it
    catch {wm geometry . 700x480+0+0} ; catch {wm geometry $utop +0+560} ; catch {wm geometry .ciw 700x200+760+620}
    catch {xschem new_schematic switch $cv} ; update
    trace add execution ::wviewer::regenerate enter ::tr_regen
    trace add execution ::wviewer::configure_apply enter ::tr_cfg_in
    trace add execution ::wviewer::configure_apply leave ::tr_cfg_out
    trace add execution ::wviewer::switch_ctx leave ::tr_sw
    mark0
    ## the Waveforms window up by the load's line, beside the sheet's window, fitted
    proc viewer_up {} {
      set ld [t_ans ase::ui::load_state_replay $::ukey $::STV] ; t_settle 1000
      catch {wm geometry [vtop] 700x420+760+40} ; catch {raise [vtop]} ; t_settle 900
      catch {xschem new_schematic switch $::cv} ; update
      return $ld
    }
    ## the sheet with an unsaved change (the sheet's window is taken first: a re-fit leaves
    ## the Waveforms window the current one)
    proc unsaved {} {
      catch {xschem new_schematic switch $::cv} ; update
      xschem wire 100 -200 200 -200
      xschem set_modify 1 ; update
    }

    ## THE SCREEN, NOT THE BOOKS. The picture of the plot's canvas as the X server holds
    ## it, {width height bytes} (three bytes a place, row by row), read with ImageMagick's
    ## `import` as test_netlist_holds_window_1924.tcl reads a window; {} where it cannot be
    proc shot {} {
      update
      set wp [vwp] ; set f [file join $::scratch shot.rgb]
      file delete $f
      if {[catch {exec import -silent -window [winfo id $wp] -depth 8 rgb:$f}] || ![file exists $f]} { return {} }
      set fd [::open $f rb] ; set d [read $fd] ; ::close $fd
      set w [winfo width $wp] ; set h [winfo height $wp]
      if {[string length $d] != $w * $h * 3} { return {} }
      return [list $w $h $d]
    }
    ## the part of a picture that the window gained over the size `old`: the columns to
    ## the right of the old width, then the rows below the old height
    proc gained {s old} {
      lassign $s w h d ; lassign $old w0 h0
      set o {}
      for {set y 0} {$y < $h} {incr y} {
        set x [expr {$y < $h0 ? $w0 : 0}]
        append o [string range $d [expr {($y * $w + $x) * 3}] [expr {($y + 1) * $w * 3 - 1}]]
      }
      return $o
    }
    ## the places at which two such parts differ; 1 when a part is of one colour
    proc differ {a b} {
      if {$a eq $b} { return 0 }
      if {[string length $a] != [string length $b]} { return -1 }
      binary scan $a cu* x ; binary scan $b cu* y
      set n 0
      foreach {r g bl} $x {r2 g2 b2} $y { if {$r != $r2 || $g != $g2 || $bl != $b2} { incr n } }
      return $n
    }
    proc plain {a} { return [expr {$a eq [string repeat [string range $a 0 2] [expr {[string length $a] / 3}]]}] }
    ## the size the engine draws the Waveforms window for (read only while that window is
    ## the current one: a switch is not a read)
    proc esize {} {
      if {[xschem get current_win_path] ne [vwp]} { return unread }
      set g [xschem globals]
      if {[regexp {xrect\[0\]\.width=(\d+)} $g -> a] && [regexp {xrect\[0\]\.height=(\d+)} $g -> b]} { return [list $a $b] }
      return unknown
    }
    proc csize {} { return [list [winfo width [vwp]] [winfo height [vwp]]] }
    ## what the screen shows against the same window after the pointer came and it was
    ## resized away and back with nothing busy (the road that fits and paints as ever):
    ## {places that differ, 1 when the second picture is of one colour there}. `old` the
    ## plot's size before a resize: only the part the window gained since is compared;
    ## {}: the whole canvas. The pointer is taken off the window before each picture: while
    ## it rests on the plot the engine draws its hover outline round the strip, in another
    ## colour, and that outline is not what the rows are about.
    proc screen_as_resized {old} {
      park ; set a [shot]
      hand_in
      grown 12 2 ; grown -12 -2
      park ; set b [shot]
      if {$a eq {} || $b eq {}} { return unread }
      if {[lrange $a 0 1] ne [lrange $b 0 1]} { return [list sizes [lrange $a 0 1] [lrange $b 0 1]] }
      if {$old eq {}} { set ga [lindex $a 2] ; set gb [lindex $b 2] } else { set ga [gained $a $old] ; set gb [gained $b $old] }
      return [list [differ $ga $gb] [plain $gb]]
    }

    if {$role eq {mid}} {
      set ld [viewer_up]
      unsaved
      set saved [file join $scratch mid_saved.sch]
      set seg [t_wr [file join $scratch session.log] \
        "xschem clear schematic\n[string repeat "xschem new_schematic create_window {}\nxschem wire 0 -1700 100 -1700\n" 6][list xschem saveas $saved schematic]\n"]
      ## the pointer rests on the sheet, where the question's box comes up
      rk m:[expr {[winfo rootx .drw] + 300}],[expr {[winfo rooty .drw] + 250}] w:200
      mark0
      ## the editor's current window after each line of the log
      set ::landed {} ; set ::intr 0
      proc ::tr_line {cmd code result op} {
        if {$::intr} { return }
        set ::intr 1
        catch {
          set w [lindex $cmd 1]
          if {$w in {clear wire saveas} || ($w eq {new_schematic} && [lindex $cmd 2] eq {create_window})} {
            lappend ::landed $w:[::xschem get current_win_path]
          }
        }
        set ::intr 0
      }
      ## once the box has its `No` the Waveforms window is resized (`resize` 1); once it has
      ## the new size, a moment more, then what is counted and a real click on `No`
      set ::during {} ; set ::click none
      proc m_step {stage {n 300}} {
        if {$stage eq {box} && [winfo exists .dialog.f1.b3]} {
          if {$::env(WRW2362_RESIZE)} { set ::want [grow 60 40] ; after 100 {m_step size} } else { after 600 {m_step click} }
          return
        }
        if {$stage eq {size} && [sized $::want]} { after 700 {m_step click} ; return }
        if {$stage eq {click} || ($n <= 0 && $stage eq {size})} {
          set ::during "[since] waits [waits] owed [owed] sem [xschem get semaphore]"
          set b .dialog.f1.b3
          set x [expr {[winfo rootx $b] + [winfo width $b] / 2}] ; set y [expr {[winfo rooty $b] + [winfo height $b] / 2}]
          set ::click real
          exec python3 $::RK $::env(DISPLAY) run m:$x,$y w:250 b:1 &
          after 5000 {m_step late}
          return
        }
        if {$stage eq {late}} { if {[winfo exists .dialog.f1.b3]} { set ::click script ; catch {.dialog.f1.b3 invoke} } ; return }
        if {$n > 0} { after 100 [list m_step $stage [expr {$n - 1}]] }
      }
      after 100 {m_step box}
      trace add execution ::xschem leave ::tr_line
      set rc [catch {replay_action_log_run $seg} ans]
      trace remove execution ::xschem leave ::tr_line
      set end [xschem get current_win_path]
      rep "mid load {$ld} raised $rc answer {$ans} click $::click"
      rep "during $::during"
      rep "landed $::landed"
      rep "atend cur $end [since] waits [waits] owed [owed]"
      ## what each window holds (asked last: it makes each window current in turn)
      set o {}
      foreach {w n} [xschem tab_list] {
        if {$w eq [vwp]} { continue }
        catch { xschem new_schematic switch $w ; lappend o "$w:[file tail [xschem get schname]]:[xschem get wires]" }
      }
      rep "sheets $o"
      rep "file [file exists $saved]"
      foreach {w n} [xschem tab_list] { catch { xschem new_schematic switch $w ; xschem set_modify 0 } }
    }

    if {$role eq {replay}} {
      park
      unsaved
      set seg [t_wr [file join $scratch session.log] \
        "[list ase::ui::load_state_replay $ukey $STV]\nxschem exit closewindow force\n"]
      set ::box {}
      ## the question's answerer: once the box has its Cancel button, a moment for the
      ## re-layout of the Waveforms window the load brought, then what is counted and Cancel
      proc answer {stage {n 300}} {
        if {$stage eq {box} && [winfo exists .dialog.f1.b2]} { set ::box "title {[wm title .dialog]}" ; after 1200 {answer cancel} ; return }
        if {$stage eq {cancel}} {
          append ::box " [since] waits [waits] owed [owed] sem [xschem get semaphore]" ; catch {.dialog.f1.b2 invoke} ; return
        }
        if {$n > 0} { after 100 [list answer $stage [expr {$n - 1}]] }
      }
      after 100 {answer box}
      set rc [catch {replay_action_log_run $seg} ans]
      set c0 [cur]
      t_settle 2000
      rep "replay raised $rc answer {$ans}"
      rep "box $::box"
      set stop 0
      catch {set stop [expr {[string first {# replay stopped at the quit line} [.ciw.l.t get 1.0 end]] >= 0}]}
      rep "stopline $stop"
      rep "after cur0 $c0 cur [cur] [since] {[lindex $::BG 0]} fit [fit] waits [waits] owed [owed] up [winfo exists [vtop]] sem [xschem get semaphore]"
      catch {raise [vtop]} ; t_settle 500
      hand_in
      rep "paid cur [cur] [since] fit [fit] band [band] waits [waits] owed [owed]"
      catch {wviewer::regenerate $ukey [wviewer::live_axes $ukey]} ; update
      rep "fitted band [band]"
      ## the screen on this road: the whole canvas
      rep "screen engine {[esize]} canvas {[csize]} whole {[screen_as_resized {}]}"
    }

    if {$role eq {pay}} {
      set ld [viewer_up]
      park
      ## asked: the times the payment was asked for (the plot's bindings call wviewer::refit_pay)
      set ::asked 0 ; set ::a0 0
      proc ::tr_pay {args} { incr ::asked }
      trace add execution ::wviewer::refit_pay enter ::tr_pay
      ## a re-fit refused under the sheet's busy window; then the mark off, the sheet's window
      ## the editor's current one, nothing busy
      proc debt {} {
        catch {xschem new_schematic switch $::cv} ; update
        set m [xschem wait_mark]
        grown 30 20
        xschem wait_unmark $m ; update
        mark0 ; set ::a0 $::asked
      }
      ## an event of the plot's canvas, through its bindings as the X server's event goes
      proc ev {type args} { event generate [vwp] $type {*}$args ; update }
      proc st {} { return "asked [expr {$::asked - $::a0}] [since] owed [owed] fit [fit] cur [cur] sem [xschem get semaphore]" }
      ## another window current, nothing busy: a motion in the plot; then the pointer's
      ## coming onto the plot (the engine makes the window current there); a motion more
      debt
      rep "w-debt load {$ld} [st]"
      ev <Motion> -x 200 -y 150 -state 0
      rep "w-other [st]"
      ev <Enter> -x 200 -y 150 -state 0
      rep "w-current [st]"
      ev <Motion> -x 206 -y 150 -state 0
      rep "w-again [st]"
      ## a key as the first event of the owing window: the keyboard is in the plot, as after
      ## the window was brought in front (a key goes to the widget that holds the keyboard)
      debt
      catch {focus -force [vwp]} ; update
      rep "k-debt [st]"
      ev <KeyPress> -keysym f
      ev <KeyRelease> -keysym f
      rep "k-key [st]"
      ## the pointer comes onto the plot with button 1 held, moves, then moves with no button
      debt
      ev <Enter> -x 200 -y 150 -state 256
      rep "h-held [st]"
      ev <Motion> -x 206 -y 150 -state 256
      rep "h-heldmove [st]"
      ev <Motion> -x 212 -y 150 -state 0
      rep "h-free [st]"
    }

    if {$role eq {screen}} {
      set ld [viewer_up]
      ## what stands while the question is up: the Waveforms window's lower right corner is
      ## dragged larger by the real pointer (the frame's grip just outside the corner); where
      ## the drag moved nothing the size is asked of the window manager; then `Cancel` by a
      ## real click
      proc l_step {stage {n 60}} {
        set top [vtop]
        if {$stage eq {box} && [winfo exists .dialog.f1.b2]} {
          set ::box 1
          set x [expr {[winfo rootx $top] + [winfo width $top] - 6}] ; set y [expr {[winfo rooty $top] + [winfo height $top] + 2}]
          catch {exec python3 $::RK $::env(DISPLAY) run m:$x,$y w:200 bd:1 w:150 \
            m:[expr {$x + $::ldx / 2}],[expr {$y + $::ldy / 2}] w:80 m:[expr {$x + $::ldx}],[expr {$y + $::ldy}] w:200 bu:1 w:200}
          after 100 {l_step size 30}
          return
        }
        if {$stage eq {size} && ([winfo width $top] - [lindex $::top0 0]) * $::ldx > 0 && ([winfo height $top] - [lindex $::top0 1]) * $::ldy > 0} {
          lappend ::how drag ; after 900 {l_step cancel} ; return
        }
        if {$stage eq {size} && $n <= 0} {
          lappend ::how asked ; set ::want [grow $::ldx $::ldy] ; after 100 {l_step asked 100} ; return
        }
        if {$stage eq {asked} && ([sized $::want] || $n <= 0)} { after 900 {l_step cancel} ; return }
        if {$stage eq {cancel}} {
          set ::during "[since] waits [waits] owed [owed] fit [fit] sem [xschem get semaphore]"
          set b .dialog.f1.b2
          set x [expr {[winfo rootx $b] + [winfo width $b] / 2}] ; set y [expr {[winfo rooty $b] + [winfo height $b] / 2}]
          exec python3 $::RK $::env(DISPLAY) run m:$x,$y w:250 b:1 &
          after 5000 {l_step late}
          return
        }
        if {$stage eq {late}} { if {[winfo exists .dialog.f1.b2]} { lappend ::how cancel-by-command ; catch {.dialog.f1.b2 invoke} } ; return }
        if {$n > 0} { after 100 [list l_step $stage [expr {$n - 1}]] }
      }
      ## A DEBT AS A DESIGNER MAKES IT: a real click on the sheet, an unsaved change (the wire
      ## is laid by its typed line), the real key that closes the sheet (`Ask Save` stands
      ## inside that key), the corner dragged while it stands, `Cancel`. Sets ::old (the
      ## plot's size before) and ::how.
      proc l_debt {dx dy} {
        set ::how {} ; set ::during {} ; set ::box 0
        set ::old [csize] ; set ::top0 [list [winfo width [vtop]] [winfo height [vtop]]]
        set ::ldx $dx ; set ::ldy $dy
        set sx [expr {[winfo rootx .drw] + 300}] ; set sy [expr {[winfo rooty .drw] + 250}]
        rk m:$sx,$sy w:300 b:1 w:300
        if {[xschem get current_win_path] ne $::cv || ![xschem get modified]} { unsaved }
        mark0
        after 100 {l_step box}
        rk k:Control_L+w w:300
        t_settle 600
      }
      rep "l-start load {$ld} pointer [rk_ok] fit [fit] canvas {[csize]}"
      ## paid by the pointer that comes onto the plot
      l_debt 170 30
      rep "l-debt1 box $::box how {$::how} during {$::during} old {$::old} canvas {[csize]} cur [cur] fit [fit] owed [owed] [since]"
      mark0
      hand_in
      rep "l-pointer cur [cur] [since] fit [fit] owed [owed] engine {[esize]} canvas {[csize]} screen {[screen_as_resized $::old]}"
      ## paid by a key typed in the plot, the pointer on no window
      l_debt 40 30
      rep "l-debt2 box $::box how {$::how} old {$::old} canvas {[csize]} cur [cur] fit [fit] owed [owed] [since]"
      park ; catch {raise [vtop]} ; catch {focus -force [vwp]} ; t_settle 400
      mark0
      rk k:f w:300
      rep "l-key cur [cur] [since] fit [fit] owed [owed] engine {[esize]} canvas {[csize]} screen {[screen_as_resized $::old]}"
      ## paid by a further resize, the pointer on no window and the sheet's window current
      l_debt 40 30
      rep "l-debt3 box $::box how {$::how} old {$::old} canvas {[csize]} cur [cur] fit [fit] owed [owed] [since]"
      park
      mark0
      grown 12 2
      rep "l-resize cur [cur] [since] fit [fit] owed [owed] engine {[esize]} canvas {[csize]} screen {[screen_as_resized $::old]}"
      ## the window made SMALLER under the question, paid by the pointer: the plot laid out
      ## for the smaller size lies wholly inside the rectangle the engine held, so the
      ## picture alone cannot tell; the engine's own size is read with it, and the whole
      ## canvas is compared
      l_debt -150 -70
      rep "l-debt4 box $::box how {$::how} old {$::old} canvas {[csize]} cur [cur] fit [fit] owed [owed] [since]"
      mark0
      hand_in
      rep "l-small cur [cur] [since] fit [fit] owed [owed] engine {[esize]} canvas {[csize]} screen {[screen_as_resized {}]}"
    }

    if {$role eq {hands}} {
      set ld [viewer_up]
      park
      rep "start load {$ld} fit [fit] waits [waits] owed [owed] bg [llength $::BG]"
      ## nothing busy: one resize
      mark0
      grown 60 40
      rep "c [since] fit [fit] waits [waits] owed [owed]"
      ## the product's question up, the window resized meanwhile
      unsaved
      mark0
      set ::during {}
      ## once the box has its Cancel button the window is resized; once it has the new size,
      ## a moment more, then what is counted and Cancel
      proc b_step {stage {n 300}} {
        if {$stage eq {box} && [winfo exists .dialog.f1.b2]} { set ::want [grow -60 -40] ; after 100 {b_step size} ; return }
        if {$stage eq {size} && [sized $::want]} { after 700 {b_step cancel} ; return }
        if {$stage eq {cancel} || ($n <= 0 && $stage eq {size})} {
          set ::during "[since] waits [waits] owed [owed] fit [fit] sem [xschem get semaphore] box [winfo exists .dialog.f1.b2]"
          catch {.dialog.f1.b2 invoke} ; return
        }
        if {$n > 0} { after 100 [list b_step $stage [expr {$n - 1}]] }
      }
      after 100 {b_step box}
      set a [t_ans ask_save {Save changes?}]
      set c0 [cur]
      rep "b-during $::during"
      ## five seconds with no event of the window
      t_settle 5000
      rep "b-alone answer {$a} cur0 $c0 cur [cur] [since] fit [fit] waits [waits] owed [owed] sem [xschem get semaphore]"
      ## the pointer comes onto the plot
      hand_in
      rep "b-paid cur [cur] [since] fit [fit] band [band] waits [waits] owed [owed]"
      catch {wviewer::regenerate $ukey [wviewer::live_axes $ukey]} ; update
      rep "b-fitted band [band]"
      ## the window busy by its mark alone; two resizes meanwhile; the pointer comes while
      ## it is busy; the mark off; the next resize
      park
      catch {xschem new_schematic switch $cv} ; update
      set m [xschem wait_mark]
      mark0
      grown 30 20 ; grown 20 10
      rep "m-wait [since] waits [waits] owed [owed] fit [fit] cur [cur]"
      hand_in
      rep "m-hand [since] owed [owed] fit [fit] cur [cur]"
      park
      xschem wait_unmark $m
      t_settle 1500
      rep "m-free [since] waits [waits] owed [owed] fit [fit] cur [cur] sem [xschem get semaphore]"
      grown 10 10
      rep "m-resized [since] waits [waits] owed [owed] fit [fit]"
      ## a window closed while it owes
      catch {xschem new_schematic switch $cv} ; update
      set m [xschem wait_mark]
      mark0
      grown -30 -20
      set top [vtop]
      rep "d-wait [since] waits [waits] owed [owed] fit [fit]"
      ## the window's own close command, as its title bar's button gives it
      set cr [t_ans uplevel #0 [wm protocol $top WM_DELETE_WINDOW]] ; t_settle 500
      rep "d-closebusy answer {$cr} up [winfo exists $top] waits [waits] noted [info exists ::wviewer::refit_owed($ukey)] [since]"
      xschem wait_unmark $m
      if {[winfo exists $top]} { catch {wviewer::close $ukey} }
      t_settle 900
      rep "d-closed up [winfo exists $top] waits [waits] noted [info exists ::wviewer::refit_owed($ukey)] [since] sem [xschem get semaphore]"
    }
  } e]} { rep "RAISED $e" ; catch {rep [string range $::errorInfo 0 900]} }
  ## every window is let go without a question
  catch {s_close_all}
  catch {xschem new_schematic switch $cv ; xschem set_modify 0}
  exit 0
}

# ───────────────────────────── THE SUITE ─────────────────────────────────────────────────
set fail 0 ; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name" ; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL" ; incr fail }
}
set HAVEX [expr {[info exists ::has_x] && [info commands winfo] ne {}}]
set scratch [test_scratch wrw2362]

## THE TEST HOME AND THE X POINTER AS THIS SUITE FOUND THEM. A suite shares its home and its
## display with the suites started after it: window places written into the home, and a
## pointer left where the next suite's window comes up, change what that suite sees. So
## every second xschem of this suite has a HOME OF ITS OWN inside the scratch folder
## (`child`), this suite's own xschem keeps no window places (`store_geom` below), and at
## its end the suite puts the pointer back where it found it (its second xschems move the
## real one). Nothing is put back into the home and nothing is deleted there: nothing is
## written. `home_snap`: every file under the home, {name size hash}, the scratch folder
## apart; `home_diff`: what differs between two of them, by name (+ made, - gone,
## ~ changed). The listing is taken of a TEST home only (the harness's throwaway, or the
## folder a person named for it): a person's own home is not walked, and row E then says
## `skip:`.
set ::home_is_test [expr {[__scratch_home_armed] && [__scratch_env XSCHEM_TEST_HOME] ne {real}}]
proc home_snap {} {
  if {!$::home_is_test} { return {} }
  set home [file normalize $::env(HOME)] ; set o {} ; set todo [list $home]
  while {[llength $todo]} {
    set d [lindex $todo 0] ; set todo [lrange $todo 1 end]
    foreach p [lsort -unique [concat [glob -nocomplain -directory $d *] [glob -nocomplain -directory $d -types hidden *]]] {
      if {[file tail $p] in {. ..} || [string first $::scratch [file normalize $p]] == 0} continue
      # The regression's own record is not this suite's: in a whole run on two lanes the display lane
      # appends to it, at the top of this home, while the suites of the other lane run (proc
      # t1_lane_spawn, tests/run_regression.tcl). Only that one file is left out of the listing.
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
proc pointer_at {} { set xy {} ; if {$::HAVEX} { catch {set xy [winfo pointerxy .]} } ; return $xy }
set ::home0 [home_snap] ; set ::ptr0 [pointer_at]
proc ::store_geom {args} {}

## a second xschem in `role` (`resize` 0: the Waveforms window is left at its size under
## the question), with its own session log: its report as a dict of the first word of
## each line, and its exit status
proc child {role {resize 1}} {
  set tag $role$resize
  set out [file join $::scratch $tag.txt]
  set ::env(WRW2362_ROLE) $role ; set ::env(WRW2362_OUT) $out ; set ::env(WRW2362_RESIZE) $resize
  set st 0
  # its home is a folder of its own: what a second xschem writes into its home (the places
  # of its windows first of all) stays out of the home this suite shares with other suites
  file mkdir [file join $::scratch home_$tag]
  if {[catch {exec env HOME=[file join $::scratch home_$tag] timeout 110 [info nameofexecutable] --pipe -q \
        --logdir [file join $::scratch log_$tag] --script [info script] \
        >& [file join $::scratch $tag.out] < /dev/null}]} {
    set st [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : -1}]
  }
  unset ::env(WRW2362_ROLE) ; unset ::env(WRW2362_OUT) ; unset ::env(WRW2362_RESIZE)
  set d [dict create status $st]
  if {[file exists $out]} {
    set f [open $out r] ; set t [read $f] ; close $f
    foreach l [split [string trim $t] \n] {
      puts "say: $tag: $l"
      set k [lindex [split $l { }] 0]
      set v [string range $l [expr {[string length $k] + 1}] end]
      dict set d $k $v
    }
  }
  return $d
}
proc dg {d k} { if {[dict exists $d $k]} { return [dict get $d $k] } ; return (none) }
## the values that follow the words `keys` in a report line, in that order
proc kv {line keys} {
  set o {}
  foreach k $keys {
    set i [lsearch -exact $line $k]
    lappend o [expr {$i < 0 ? {(none)} : [lindex $line [expr {$i + 1}]]}]
  }
  return $o
}

if {[catch {

## ── F: the question ──────────────────────────────────────────────────────────────────
set cur [xschem get current_win_path]
dict set ::wviewer::windows wrw2362_other [dict create top {} win_path .wrw2362.drw]
dict set ::wviewer::windows wrw2362_here  [dict create top {} win_path $cur]
set a0 [catch {wviewer::ctx_free wrw2362_other} f0]
set m [xschem wait_mark]
catch {wviewer::ctx_free wrw2362_other} f1
catch {wviewer::ctx_free wrw2362_here} f2
set s1 [xschem get semaphore] ; set w1 [xschem get current_win_path]
xschem wait_unmark $m
catch {wviewer::ctx_free wrw2362_other} f3
catch {wviewer::ctx_free wrw2362_gone} f4
dict unset ::wviewer::windows wrw2362_other
dict unset ::wviewer::windows wrw2362_here
check "F1 the question whether the editor would give a Waveforms window its context now\
 (wviewer::ctx_free): yes while the window that is current is not busy, no while it is\
 busy, yes while the window that is current is the Waveforms window's own (busy or not),\
 yes again when the mark is off, no for a window that is not there (raised; free; busy;\
 own window, busy; free again; no such window)" \
  [list $a0 $f0 $f1 $f2 $f3 $f4] [list 0 1 0 1 1 0]
check "F2 asking it switches nothing and marks nothing: while the mark was on, the count\
 was the mark's own and the current window the one before; after it the count is 0 (count\
 under the mark; same window; count after)" \
  [list $s1 [expr {$w1 eq $cur}] [xschem get semaphore]] [list 1 1 0]

if {!$HAVEX} {
  puts "skip: R1 A1 A2 B1 N1 P1 C1 M1 D1 W1 K1 H1 S1 S2 S3 S4 S5 need a display (a Waveforms window is a window of the screen)"
} else {

## ── R: a question in the middle of a log ─────────────────────────────────────────────
## the same log first with the Waveforms window left at its size under the box: where its
## lines land is what the row asks of the log with the window resized
set q [child mid 0]
set r [child mid 1]
if {[lindex [dg $r built] end] ne {1} || [kv [dg $r mid] click] ne {real} || [kv [dg $q mid] click] ne {real}} {
  puts "skip: R1 needs the X server's own pointer for the click on `No` (tests/headless/real_keys.py: [lindex [dg $r built] end]; the click: [kv [dg $r mid] click])"
} else {
check "R1 a log with a question in its middle (xschem clear schematic on a sheet with an\
 unsaved change), then six times a new window and a wire, then a save into the scratch\
 folder; the Waveforms window resized while `Ask Save` is up, `No` by a real click: the\
 window owes its re-fit and nothing was regenerated, refused or raised by the log's end;\
 the replay's answer, the editor's current window after each line, the sheet and the\
 wires of each window and the saved file are those of the same log with the Waveforms\
 window left at its size: every new window holds its wire, the save's name is on the last\
 (both ended by themselves; both replays ran to their end; under the box: regenerations,\
 refusals, background errors, calls asked for, owing; at the log's end the same; current\
 window after each line the same; the windows' sheets and wires the same; the file\
 written in both; the last new window is the current one at the end, holds 1 wire and\
 the save's name; lines whose window was noted)" \
  [list [list [dg $q status] [dg $r status]] [list [kv [dg $q mid] answer] [kv [dg $r mid] answer]] \
        [kv [dg $r during] {regen refused bg waits owed}] \
        [kv [dg $r atend] {regen refused bg waits owed}] \
        [expr {[dg $r landed] eq [dg $q landed]}] [expr {[dg $r sheets] eq [dg $q sheets]}] \
        [list [dg $q file] [dg $r file]] \
        [expr {[kv [dg $r atend] cur] eq [lindex [split [lindex [dg $r landed] end] :] 1] &&
               [lsearch -exact [dg $r sheets] "[kv [dg $r atend] cur]:mid_saved.sch:1"] >= 0}] \
        [llength [dg $r landed]]] \
  [list {0 0} {1 1} {0 0 0 0 1} {0 0 0 0 1} 1 1 {1 1} 1 14]
}

## ── A: a replay that ends at the quit's question ─────────────────────────────────────
set r [child replay]
check "A1 a log whose lines load a state that brings the Waveforms window and then quit,\
 given again on a sheet with an unsaved change: the quit's question `Ask Save` comes; while\
 it waits the re-layout of the Waveforms window made no regeneration, asked the editor for\
 no context that was refused, raised no background error, left no call to come and noted\
 the window as owing; the replay ends at the quit's line (the second xschem ended by\
 itself; the state was built with its Waveforms window open; the question and what was\
 counted while it waited; the replay's answer; its sentence of the quit's line)" \
  [list [dg $r status] [kv [dg $r built] viewer-open] [dg $r box] [dg $r replay] [dg $r stopline]] \
  [list 0 1 {title {Ask Save} regen 0 refused 0 bg 0 waits 0 owed 1 sem 1} {raised 0 answer {0}} 1]
set aft [dg $r after]
if {[kv [dg $r built] pointer] ne {1}} {
  puts "skip: A2 needs the X server's own pointer (tests/headless/real_keys.py)"
} else {
check "A2 after Cancel nothing is paid by itself: two seconds later no regeneration, the\
 window still owing, the sheet's window the editor's current one as at the answer; the\
 pointer brought onto the plot pays: one regeneration, the plot filled for the size the\
 window has, nothing owed, and the rows under the lowest strip are those of a plot\
 regenerated by hand at that size (after Cancel: current window at the answer and two\
 seconds later, regenerations, refusals, background errors, filled, calls, owing, the\
 window up, the busy count; after the pointer: regenerations, refusals, background\
 errors, filled, owing; rows under the plot the same)" \
  [list [kv $aft {cur0 cur regen refused bg fit waits owed up sem}] \
        [kv [dg $r paid] {regen refused bg fit owed}] \
        [expr {[kv [dg $r paid] band] eq [kv [dg $r fitted] band]}]] \
  [list {1 1 0 0 0 0 0 1 1 0} {1 0 0 1 0} 1]
}

## ── B, N, P, C, M, D: a hand's roads ─────────────────────────────────────────────────
set h [child hands]
check "C1 with nothing busy a resize of the Waveforms window is one regeneration, at once,\
 as before: no refusal, no background error, the plot filled for the new size, no call\
 left, nothing owed (the second xschem ended by itself; the Waveforms window was up and\
 fitted at the start; regenerations, refusals, background errors, filled, calls, owing)" \
  [list [dg $h status] [kv [dg $h start] {load fit}] [kv [dg $h c] {regen refused bg fit waits owed}]] \
  [list 0 {1 1} {1 0 0 1 0 0}]
check "B1 the question `Ask Save` of the schematic window up, the Waveforms window resized\
 meanwhile: while the question waits no regeneration, no refused context, no background\
 error, no call to come, the window owing, the plot still filled for the old size\
 (regenerations, refusals, background errors, calls, owing, filled, the busy count; the\
 question was up)" \
  [list [kv [dg $h b-during] {regen refused bg waits owed fit sem}] [kv [dg $h b-during] box]] \
  [list {0 0 0 0 1 0 1} 1]
check "N1 nothing is paid by itself: five seconds after Cancel, with the pointer on no\
 window, no regeneration, no call to come, the window still owing, the plot at the old\
 size, and the editor's current window the sheet's, as at the answer (the answer; current\
 window at the answer and five seconds later; regenerations, refusals, background\
 errors, filled, calls, owing, the busy count)" \
  [list [kv [dg $h b-alone] answer] [kv [dg $h b-alone] {cur0 cur}] [kv [dg $h b-alone] {regen refused bg fit waits owed sem}]] \
  [list {{}} {1 1} {0 0 0 0 0 1 0}]
if {[kv [dg $h built] pointer] ne {1}} {
  puts "skip: P1 and the pointer's part of M1 need the X server's own pointer (tests/headless/real_keys.py)"
} else {
check "P1 the pointer brought onto the plot of the owing window pays: the engine has made\
 the Waveforms window current by then, one regeneration, no refusal, the plot filled for\
 the size the window has, nothing owed; the rows under the lowest strip are those of a\
 plot regenerated by hand (current window: 2 is the Waveforms window; regenerations,\
 refusals, background errors, filled, calls, owing; rows under the plot the same)" \
  [list [kv [dg $h b-paid] cur] [kv [dg $h b-paid] {regen refused bg fit waits owed}] \
        [expr {[kv [dg $h b-paid] band] eq [kv [dg $h b-fitted] band]}]] \
  [list 2 {1 0 0 1 0 0} 1]
check "M1a the schematic window busy by its mark, the pointer brought onto the plot of the\
 owing window meanwhile: nothing is paid, the sheet's window stays the current one\
 (regenerations, refusals, background errors, owing, filled, current window)" \
  [kv [dg $h m-hand] {regen refused bg owed fit cur}] {0 0 0 1 0 1}
}
check "M1 the schematic window busy by its mark, two resizes of the Waveforms window\
 meanwhile: one debt, no call to come, nothing regenerated, the sheet's window the\
 current one; with the mark off nothing is paid by itself; the next resize pays: one\
 regeneration, the plot fits, nothing owed (while busy: regenerations, refusals,\
 background errors, calls, owing, filled, current window; the mark off: regenerations,\
 calls, owing, filled, current window, the busy count; after the resize: regenerations,\
 refusals, background errors, calls, owing, filled)" \
  [list [kv [dg $h m-wait] {regen refused bg waits owed fit cur}] \
        [kv [dg $h m-free] {regen waits owed fit cur sem}] \
        [kv [dg $h m-resized] {regen refused bg waits owed fit}]] \
  [list {0 0 0 0 1 0 1} {0 0 1 0 1 0} {1 0 0 0 0 1}]
check "D1 a Waveforms window closed by its own close command while it owes its re-fit\
 behind a busy schematic window: the window goes, no note is left for it, nothing is\
 regenerated, no background error, also after the mark is off (while it owed:\
 regenerations, refusals, background errors, calls, owing; after the close: the window\
 up, a note; with the mark off: the window up, calls, a note, regenerations, refusals,\
 background errors, the busy count)" \
  [list [kv [dg $h d-wait] {regen refused bg waits owed}] [kv [dg $h d-closebusy] {up noted}] \
        [kv [dg $h d-closed] {up waits noted regen refused bg sem}]] \
  [list {0 0 0 0 1} {0 0} {0 0 0 0 0 0 0}]

## ── W, K, H: the payment's own conditions ────────────────────────────────────────────
set y [child pay]
set S {asked regen refused bg owed fit cur sem}
check "W1 a Waveforms window owing its re-fit, nothing busy any more and the SHEET'S window\
 the editor's current one: a motion in the plot asks for the payment and nothing is paid:\
 no regeneration, the window still owing, the sheet's window still the current one; the\
 pointer's coming onto the plot makes the Waveforms window current and pays once; a motion\
 more pays nothing again (the second xschem ended by itself; each: payments asked for,\
 regenerations, refusals, background errors, owing, filled, current window (1 the\
 sheet's, 2 the Waveforms window's), the busy count; the debt; the motion with another\
 window current; the pointer's coming; a motion more)" \
  [list [dg $y status] [kv [dg $y w-debt] $S] [kv [dg $y w-other] $S] [kv [dg $y w-current] $S] [kv [dg $y w-again] $S]] \
  [list 0 {0 0 0 0 1 0 1 0} {1 0 0 0 1 0 1 0} {2 1 0 0 0 1 2 0} {3 1 0 0 0 1 2 0}]
check "K1 a key typed in the plot of an owing Waveforms window, as the first event that\
 window gets (the keyboard in the plot, the sheet's window still the current one): the\
 engine makes the window current at the key and the payment is made there: one\
 regeneration, the plot fits, nothing owed (the same figures; the debt with the keyboard\
 in the plot; after the key)" \
  [list [kv [dg $y k-debt] $S] [kv [dg $y k-key] $S]] \
  [list {0 0 0 0 1 0 1 0} {1 1 0 0 0 1 2 0}]
check "H1 the pointer comes onto the owing plot with a button held: the Waveforms window\
 is current, the payment is asked for and nothing is paid; a motion with the button still\
 held asks for nothing and pays nothing; the next motion with no button pays: one\
 regeneration, the plot fits, nothing owed (the same figures; the coming with the\
 button; the motion with it; the motion without)" \
  [list [kv [dg $y h-held] $S] [kv [dg $y h-heldmove] $S] [kv [dg $y h-free] $S]] \
  [list {1 0 0 0 1 0 2 0} {1 0 0 0 1 0 2 0} {2 1 0 0 0 1 2 0}]

## ── S: the screen after the payment ──────────────────────────────────────────────────
## The rows above read the plot's books (the size last filled, the debt). These read the
## X server's own picture of the plot's canvas: the part the window gained under the
## question (to the right of and below the old rectangle) must show what the same window
## shows after it was resized away and back with nothing busy.
set z [child screen]
## one debt and its payment: {the question stood; the plot's canvas larger after the drag
## (way 1) or smaller (way -1);
## after `Cancel`: current window, filled, owing, regenerations, refusals, background
## errors} and {after the payment: current window, regenerations, refusals, background
## errors, filled, owing; the engine draws for the canvas's size; places of the gained
## part that differ, that part of one colour}
proc s_figs {z debt paid {way 1}} {
  set d [dg $z $debt] ; set p [dg $z $paid]
  lassign [kv $d {old canvas}] o c
  set grew [expr {[llength $o] == 2 && [llength $c] == 2 && ([lindex $c 0] - [lindex $o 0]) * $way > 0 && ([lindex $c 1] - [lindex $o 1]) * $way > 0}]
  return [list [list [kv $d box] $grew {*}[kv $d {cur fit owed regen refused bg}]] \
               [list {*}[kv $p {cur regen refused bg fit owed}] [expr {[kv $p engine] eq [kv $p canvas]}] {*}[lindex [kv $p screen] 0]]]
}
set S_OK [list {1 1 1 0 1 0 0 0} {2 1 0 0 1 0 1 0 0}]
if {[kv [dg $z l-start] pointer] ne {1}} {
  puts "skip: S1 S2 S3 S4 S5 need the X server's own pointer and keys (tests/headless/real_keys.py)"
} elseif {[lindex [kv [dg $z l-pointer] screen] 0] eq {unread}} {
  puts "skip: S1 S2 S3 S4 S5 need the picture of the plot's window as the X server holds it (ImageMagick's import could not read it here)"
} else {
check "S1 THE SCREEN AFTER THE POINTER PAID. By the real keys and the real pointer: a click\
 on the sheet (it has a wire laid by its typed line), Ctrl-w (`Ask Save` stands inside\
 the key), the Waveforms window's lower right corner dragged larger while it stands,\
 `Cancel` by a real click, then the pointer onto the plot: the re-fit is paid AND the\
 part the window gained shows the plot laid out for the window's size, place for place\
 what the same window shows after a resize away and back with nothing busy (the\
 question stood; the plot's canvas larger;\
 after `Cancel`: current window (1 the sheet's), filled, owing, regenerations, refusals,\
 background errors; after the pointer: current window (2 the Waveforms window's),\
 regenerations, refusals, background errors, filled, owing, the engine draws for the\
 canvas's size, places of the gained part that differ, that part of one colour)" \
  [s_figs $z l-debt1 l-pointer] $S_OK
check "S2 THE SCREEN AFTER A KEY PAID. The same debt, the pointer taken off every window,\
 the keyboard in the plot, the real key f: paid, and the gained part shows the plot (the\
 same figures)" \
  [s_figs $z l-debt2 l-key] $S_OK
check "S3 THE SCREEN AFTER A FURTHER RESIZE PAID. The same debt, the pointer on no window\
 and the sheet's window still the current one, the Waveforms window resized once more:\
 paid, and the part gained since the debt began shows the plot (the same figures)" \
  [s_figs $z l-debt3 l-resize] $S_OK
check "S4 THE SCREEN ON THE REPLAY'S ROAD. The log that loads the state and quits, `Cancel`\
 at the quit's question, the pointer onto the plot of the window that owed (rows A1 and\
 A2): the engine draws the window for the size of its canvas, and the whole canvas shows\
 place for place what it shows after a resize away and back with nothing busy (the\
 engine's size is the canvas's; places that differ; the canvas of one colour)" \
  [list [expr {[kv [dg $r screen] engine] eq [kv [dg $r screen] canvas]}] {*}[lindex [kv [dg $r screen] whole] 0]] {1 0 0}
check "S5 THE SCREEN AFTER THE WINDOW WAS MADE SMALLER. The road of S1 with the corner\
 dragged INWARD while `Ask Save` stands, `Cancel` by a real click, then the pointer onto\
 the plot: paid, the engine draws for the canvas's size (a plot laid out for the smaller\
 size fits inside the rectangle the engine held before, so the picture can be right\
 while the engine's size is not: both are read), and the WHOLE canvas shows place for\
 place what the same window shows after a resize away and back with nothing busy (the\
 figures of S1, with the plot's canvas smaller after the drag and the places of the\
 whole canvas)" \
  [s_figs $z l-debt4 l-small -1] $S_OK
}
}

} err]} { puts "FAIL: the suite raised: $err : FAIL" ; incr fail ; catch {puts [string range $::errorInfo 0 1200]} }

## ── E: the suite's end ───────────────────────────────────────────────────────────────
## the pointer back where this suite found it (here, after the rows' own `catch`, so that a
## row that failed or a suite that stopped early leaves it there too)
if {$HAVEX && [llength $::ptr0] == 2 && [lindex $::ptr0 0] >= 0 && [pointer_at] ne $::ptr0} {
  catch {exec python3 [file join $here real_keys.py] $::env(DISPLAY) run m:[lindex $::ptr0 0],[lindex $::ptr0 1]}
  update
}
if {$::home_is_test} {
  check "E1 this suite leaves the test home and the X pointer as it found them: every file\
 under the home has the name, the size and the hash it had at the suite's start, none is\
 made and none is gone, and the pointer stands where it stood (what differs in the home,\
 by name; the pointer's place)" \
    [list [home_diff $::home0 [home_snap]] [pointer_at]] [list {} $::ptr0]
} else {
  puts "skip: E1 the home of this run is a person's own, not a test home (run by hand, or XSCHEM_TEST_HOME=real): it is not walked, so what this suite leaves in it is not compared (tests/headless/run_suites.sh gives the suite a test home)"
}

if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
} else {
  puts "RESULT: $fail FAILED ($npass passed)"
}
