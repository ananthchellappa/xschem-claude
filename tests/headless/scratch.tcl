## File: tests/headless/scratch.tcl
## Shared scratch-directory discipline for the headless tests.
##
## A headless test usually needs a private throw-away directory: netlist output,
## a synthetic library.defs, a USER_CONF_DIR to keep xschem's config writes off
## the developer's real ~/.xschem. The hand-rolled idiom was
##
##     set scratch [file normalize [file join [pwd] _tag_[pid]]]
##     file delete -force $scratch; file mkdir $scratch
##     ...
##     file delete -force $scratch          ;# last line of the test
##
## which leaks the directory on every path that does not reach that last line:
## an early `SKIP -> exit` guard, an uncaught Tcl error, a segfault, a timeout
## kill, Ctrl-C. Because [pwd] is normally the repo root, the corpses pile up
## there as `_tag_<pid>` dirs. `.gitignore` hides them from `git status`, so the
## pile grows unnoticed. See doc/claude/issues/0148-scratch-dir-leak-recurrence.md
## (and commit cf57955c, which fixed two individual tests but left the class).
##
## Usage:
##     source [file join [file dirname [info script]] scratch.tcl]
##     set scratch [test_scratch vpwl]
##
## `test_scratch` gives you an empty directory and takes over its lifetime:
##   * it lives under tests/headless/.scratch/ (gitignored), NOT the repo root,
##     so even a leak never litters the working tree the developer looks at;
##   * it is deleted on every `exit` -- including `exit 1` from a failing test
##     and an early skip-guard `exit 0` -- because `exit` itself is wrapped;
##   * anything that survives even that (SIGKILL, segfault, timeout) is swept by
##     the NEXT run: on first use we delete sibling scratch dirs whose owning pid
##     is gone. So the pile is self-healing rather than monotonically growing.
##
## Override the location with $env(XSCHEM_TEST_SCRATCH) if a test needs the
## scratch tree somewhere else (e.g. a tmpfs).

## Directories this process owns; emptied by __scratch_cleanup_all.
if {![info exists ::__scratch_dirs]} { set ::__scratch_dirs {} }

## Legacy scratch locations swept for dead-pid corpses on first use: the repo
## root and tests/headless itself, the two cwds tests have historically run from.
## Resolve the repo NOW, while [info script] still names this file -- inside a
## proc called from a test it would name the test instead.
set ::__scratch_home [file normalize [file join [file dirname [info script]] .. ..]]
proc __scratch_repo {} { return $::__scratch_home }

proc __scratch_root {} {
  if {[info exists ::env(XSCHEM_TEST_SCRATCH)] && $::env(XSCHEM_TEST_SCRATCH) ne {}} {
    return [file normalize $::env(XSCHEM_TEST_SCRATCH)]
  }
  return [file normalize [file join [__scratch_repo] tests headless .scratch]]
}

## Is $p a live process? Conservative: when we cannot tell, answer "alive" so a
## sweep never removes a directory that another running test still owns.
proc __scratch_pid_alive {p} {
  if {![string is integer -strict $p]} { return 1 }
  if {[file isdirectory /proc]} { return [file exists /proc/$p] }
  if {[catch {exec kill -0 $p} err]} {
    ## "no such process" is the only error that proves it is gone; a missing
    ## kill(1) or an EPERM must not be read as "dead".
    return [expr {![string match -nocase {*no such process*} $err]}]
  }
  return 1
}

## Remove `_<tag>_<pid>` directories in $dir whose pid is dead. The age floor is
## belt-and-braces against pid reuse on a box that just wrapped its pid space.
proc __scratch_sweep {dir {min_age 300}} {
  if {![file isdirectory $dir]} return
  set now [clock seconds]
  foreach d [glob -nocomplain -directory $dir -type d {_*_[0-9]*}] {
    set base [file tail $d]
    if {![regexp {^_.*_([0-9]+)$} $base -> p]} continue
    if {$p eq [pid]} continue
    if {[__scratch_pid_alive $p]} continue
    if {[catch {file mtime $d} mt]} continue
    if {$now - $mt < $min_age} continue
    catch {file delete -force $d}
  }
}

## Delete every scratch dir this process owns. Called from the wrapped `exit`.
proc __scratch_cleanup_all {} {
  ## xschem's exit path writes window geometry into USER_CONF_DIR; if a test
  ## pointed that at its scratch dir the write would either fault or RE-CREATE
  ## the directory we just deleted (that is where the stale
  ## tests/headless/_nhangle_*/geometry corpses came from). No-op it first.
  catch {proc ::store_geom {args} {}}
  foreach d $::__scratch_dirs { catch {file delete -force $d} }
  set ::__scratch_dirs {}
}

## Wrap `exit` once, so cleanup runs on the failing-test `exit 1` and on every
## early skip-guard `exit 0` as well as the normal end of the script.
if {[info commands ::__scratch_real_exit] eq {}} {
  rename ::exit ::__scratch_real_exit
  proc ::exit {{code 0}} {
    catch {__scratch_cleanup_all}
    ::__scratch_real_exit $code
  }
}

## Create and return an empty scratch directory owned by this process.
proc test_scratch {tag} {
  if {![info exists ::__scratch_swept]} {
    set ::__scratch_swept 1
    set repo [__scratch_repo]
    ## Every directory an unconverted test has been observed to drop a corpse
    ## in: the scratch root, plus the four cwds tests get launched from and the
    ## one non-[pwd] root (test_sweep_diff.tcl anchors at tests/).
    foreach d [list [__scratch_root] $repo \
                    [file join $repo tests] [file join $repo tests headless] \
                    [file join $repo src]] {
      catch {__scratch_sweep $d}
    }
  }
  set root [__scratch_root]
  catch {file mkdir $root}
  set d [file normalize [file join $root _${tag}_[pid]]]
  file delete -force $d
  file mkdir $d
  if {[lsearch -exact $::__scratch_dirs $d] < 0} { lappend ::__scratch_dirs $d }
  return $d
}

## The directory xschem took as its STARTUP directory: where it names an
## untitled buffer and writes that buffer's `untitled~.sch` autosave. It is
## $PWD when set, else getcwd() -- Tcl_AppInit in src/xinit.c prefers $PWD
## because it keeps symlinks -- and it is NOT always [pwd]: run_suites.sh hands
## every run a private $PWD (suite_cwd.sh), and T1's display lane hands its
## cases one of their own (T1_LANES, tests/run_regression.tcl), while the cwd
## stays where it was. A row asserting "no untitled backup was written in the
## startup directory" must look HERE, or it watches a directory xschem never
## writes and passes on a suite that does -- and, under T1_LANES=2, watches the
## one the OTHER lane writes.
proc test_startup_dir {} {
  if {[info exists ::env(PWD)] && $::env(PWD) ne {}} { return $::env(PWD) }
  return [pwd]
}

## Drop a scratch dir early (optional; exit-time cleanup already covers it).
proc test_scratch_drop {d} {
  set i [lsearch -exact $::__scratch_dirs $d]
  if {$i >= 0} { set ::__scratch_dirs [lreplace $::__scratch_dirs $i $i] }
  catch {file delete -force $d}
}

## ---------------------------------------------------------------------------
## Simulator-registry isolation (issue 1377)
## ---------------------------------------------------------------------------
## `src/xschem.tcl` calls `ase::sim_load_conf` once at startup, beside the other
## startup loaders, so EVERY `--script` suite begins with whatever is in the
## person's own `~/.xschem/ase_simulators` already registered, already in force,
## and already answering `ase::sim_status`. SIX suites pinned expectations
## against that answer and went red the day the developer registered a build:
## `test_ase_core` 7, `test_ase_persist` 5, `test_ase_final` 3,
## `test_ase_preflight` 2 and `test_ase_sod_case` 11 failures, plus
## `test_ase_final_gf180` which ABORTS on a registry naming a program that is
## not there. All six are ALL PASS under a HOME with no registry: same tree,
## same commit, same binary — see
## doc/claude/issues/1377-four-ase-suites-read-the-developers-simulator-registry.md
##
## ⚠ NOTHING HERE TOUCHES A FILE, AND THAT IS THE POINT. The obvious remedy —
## move `~/.xschem/ase_simulators` aside for the duration — writes the user's
## live data and loses it on any abort, and there are two aborts in this very
## defect's own measurements. The registry is already in MEMORY by the time a
## suite's first line runs, so clearing memory is both sufficient and the only
## safe move. The user's file is never read, written, renamed or backed up.
##
## ⚠ OPT-IN, NOT AUTOMATIC, and deliberately not folded into `test_scratch`.
## 171 suites source this file and 66 of them speak `ase::`; several are ABOUT
## the registry (`test_ase_simreg_0931`, `test_sim_casemode_registry`) and build
## their own fixtures in it. A clear that arrived as a side effect of asking for
## a directory would be a second invisible dependency replacing the first. The
## call is one greppable line at the top of a suite, which is also how a reader
## sees the suite DECLARING its independence instead of inheriting it.

## Forget every registered simulator, every measured capability, and the rc-layer
## seeds that could put one back. Safe to call more than once, safe to call in a
## tree where `ase.tcl` was never sourced, and never raises.
proc test_sim_registry_isolate {} {
  ## ⚠ AND NOTHING THIS SUITE REGISTERS MAY REACH THE DISK (2026-09-08).
  ## `ase::sim_register` / `ase::sim_unregister` now persist the registry at the
  ## moment it changes -- the user's ruling, and the repair for a Command-window
  ## registration that vanished at the next start. Their target is
  ## $::USER_CONF_DIR/ase_simulators, i.e. the developer's REAL list when a
  ## suite has not redirected it, so a suite that registers `/bin/sh` as a
  ## simulator would take away the build they actually use. Clearing the
  ## autosave seam is how this helper keeps the promise it already makes above:
  ## nothing here touches a file. A suite whose SUBJECT is the saving
  ## (test_ase_simreg_0931, test_ase_simdlg_0937) does not call this helper --
  ## it redirects ::USER_CONF_DIR into its own scratch instead, and keeps the
  ## real writer under test.
  catch {set ::ase::sim_autosave 0}
  ## the conf layer + the session layer + the choice in force
  catch {ase::sim_clear}
  ## measured capability answers are keyed on a resolved path: a cleared
  ## registry must not leave the OLD program's `altshow` verdict behind, which
  ## is what moved test_ase_core's C5b/C6/C8 save tier.
  catch {ase::sim_caps_clear}
  ## the rc layer, so nothing re-seeds from a workarea rc or a startup file
  set ::ASE_SIMULATORS {}
  set ::ASE_SIMULATOR  {}
  return {}
}
## ⚠ THE LAST THREE LINES ABOVE ARE FENCED BY `ISO1377b` IN test_ase_core.tcl,
## NOT BY THE PER-SUITE ROW. MEASURED on this box: at the instant a suite's first
## line runs the capability cache is EMPTY and both rc seeds are `{}`, so no HOME
## anyone can construct reds them — they guard a WORKAREA rc (layer 1 of the
## registry design) and a suite that probes before it isolates. ISO1377b builds
## that dirty precondition itself and demands all three clears undo it, because a
## line nothing can red is a line that quietly stops working.


## The registry's observable state, as the four things a suite actually depends
## on: how many entries exist, which is in force, which entry the resolver
## attributes an `ngspice` run to, and whether that answer came from the PATH or
## from the registry. An isolated suite reads {0 {} {} path}.
proc test_sim_registry_state {} {
  set n 0 ; set sel {} ; set entry {} ; set src {}
  catch {set n   [llength [ase::sim_list]]}
  catch {set sel [ase::sim_selected]}
  catch {
    set s [ase::sim_status ngspice]
    set entry [dict get $s entry]
    set src   [dict get $s source]
  }
  return [list $n $sel $entry $src]
}

## ---------------------------------------------------------------------------
## The stall watchdog (issue 1403)
## ---------------------------------------------------------------------------
## A SUITE THAT HANGS MUST SAY SO. On 2026-09-11 `test_ase_optier_0963` printed
## 86 of its 103 rows on the display arm, stopped after row N3, and sat there for
## EIGHT HOURS AND SEVEN MINUTES. A suite that is slow and a suite that is wedged
## emit byte-identical output -- none -- so nothing could tell them apart and
## nothing woke anyone. Write-up:
## doc/claude/code_analysis/a_hung_suite_and_an_unbounded_wait.md
##
## ⚠ THIS IS THE LAYER THAT WORKS WHEN NOTHING WRAPS THE RUN, which is the only
## gap the shipped drivers leave. `run_suites.sh` already wraps every arm in
## `timeout 200` and `full_audit.sh` in `timeout 300`, and both print a stall as
## its own named verdict. Neither can reach the command that is actually typed
## most often in a working session:
##
##     ./src/xschem --nogui --pipe -q --nolog --script tests/headless/<t>.tcl
##
## Nothing arms that and nothing bounds it -- and a hand-rolled `for` loop around
## it is exactly what was running for those eight hours. This watchdog rides
## INSIDE the suite, so it is armed by the suite being a suite rather than by the
## caller remembering anything.
##
## ⚠ IT IS NOT A GENERAL TIMEOUT AND MUST NOT BE SOLD AS ONE. A Tcl `after` timer
## fires only when the interpreter reaches the event loop. Measured 2026-09-11
## against this binary, three hang shapes:
##
##     hang in `vwait` / `tkwait`    watchdog FIRES         <- issue 1375's modal
##     hang in a blocking `exec`     watchdog does NOT fire
##     hang in a busy Tcl loop       watchdog does NOT fire
##
## The one class it covers is the class that bit: `descend_schematic()` calling
## `tcl_call("ask_save")` behind a gate that tests `has_x` alone, a `tkwait` under
## `--script` that nothing can click (issue 1375). For the other two shapes the
## answer is still an EXTERNAL bound -- `run_suites.sh`, or a bare `timeout` on
## the command -- and `tests/run_regression.tcl` now carries one on each of its
## four `exec` sites, which is where the other half of 1403 lives. Row **W13** of
## `test_suite_watchdog_1403.tcl` pins this limitation by measurement, so the
## paragraph cannot drift away from the code.
##
## ⚠ THE BUDGET IS DELIBERATELY LARGER THAN EITHER SHIPPED DRIVER'S. A run under
## one of them must report THAT driver's verdict, with that driver's number in
## it; a watchdog that preempted `run_suites.sh` at a different number would
## replace an accurate `TIMEOUT | <suite> (after 200s)` with a confusing one.
## This exists to bound the UNWRAPPED case, not to compete with the wrapped one.
##
##     XSCHEM_SUITE_WATCHDOG_MS   milliseconds; 0 disables; unset -> 900000
##
## On firing it prints ONE line -- to stdout AND to stderr, because a caller that
## captured only one of them would otherwise still see a silent death -- and
## exits **124**, the code `timeout(1)` uses and the code `run_suites.sh` already
## classifies as `TIMEOUT` (run_suites.sh:195). So a stall stays a NAMED OUTCOME
## in every reader that already exists, with no reader change required.
##
## ⚠ AND IT EXITS CLEANLY, WHICH AN EXTERNAL KILL CANNOT. `exit` here is the
## WRAPPED exit above, so the scratch dirs are removed on the way out. Measured
## on the same hang: killed externally by SIGTERM the binary takes its emergency
## -save path and leaves `/tmp/xschem_emergencysave_*` plus the suite's scratch
## dir behind. Row **W12** pins the cleanup.

## The budget, in ms. A malformed env value is ignored rather than obeyed: a
## typo must not silently disarm the only bound on an unwrapped run.
proc __wd_budget_ms {} {
  if {[info exists ::env(XSCHEM_SUITE_WATCHDOG_MS)]} {
    set v [string trim $::env(XSCHEM_SUITE_WATCHDOG_MS)]
    if {[string is integer -strict $v] && $v >= 0} { return $v }
  }
  return 900000
}

## The suite's own file, not this one. `info script` inside a sourced library
## names the LIBRARY; frame 1 is the outermost script, which is the suite.
proc __wd_suite_name {} {
  if {![catch {info frame 1} d] && [dict exists $d file]} {
    set f [dict get $d file]
    if {$f ne {}} { return [file tail $f] }
  }
  return [file tail [info script]]
}

## Remember the last line the suite wrote to stdout, so the watchdog can say
## WHERE it stopped rather than merely that it stopped. "86 of 103 rows, stops
## after row N3" is the finding; "it hung" is what an external timeout can
## already tell you. Cost is one string assignment per `puts`.
##
## Every `puts` form is handled: `puts s`, `puts -nonewline s`, `puts chan s`,
## `puts -nonewline chan s`. Only stdout is recorded -- a suite writing its own
## log through a file channel is not producing progress output. The delegation
## is `eval` on a properly-built list, which is quoting-safe and works on 8.4.
if {[info commands ::__wd_real_puts] eq {}} {
  rename ::puts ::__wd_real_puts
  proc ::puts {args} {
    catch {
      set a $args
      if {[string equal [lindex $a 0] {-nonewline}]} { set a [lrange $a 1 end] }
      if {[llength $a] == 1} {
        set ::__wd_last [string trim [lindex $a 0]]
      } elseif {[llength $a] == 2 &&
                [lsearch -exact {stdout ::stdout} [lindex $a 0]] >= 0} {
        set ::__wd_last [string trim [lindex $a 1]]
      }
    }
    eval [linsert $args 0 ::__wd_real_puts]
  }
}

## Fire: say it once on both streams, then leave through the wrapped exit.
proc __wd_fire {} {
  set last {}
  if {[info exists ::__wd_last] && [string trim $::__wd_last] ne {}} {
    set last $::__wd_last
  } else {
    set last {(the suite printed nothing)}
  }
  set who {a suite}
  if {[info exists ::__wd_suite]} { set who $::__wd_suite }
  set ms 0
  if {[info exists ::__wd_budget]} { set ms $::__wd_budget }
  set msg "###### WATCHDOG TIMEOUT ###### $who exceeded ${ms}ms -- last output: $last"
  catch { ::__wd_real_puts stdout $msg ; flush stdout }
  catch { ::__wd_real_puts stderr $msg ; flush stderr }
  ## 124 is timeout(1)'s code and run_suites.sh already reads it as TIMEOUT.
  exit 124
}

## Arm once. A second `source` of this file must not stack a second timer.
if {![info exists ::__wd_armed]} {
  set ::__wd_armed 1
  set ::__wd_budget [__wd_budget_ms]
  set ::__wd_suite  [__wd_suite_name]
  if {$::__wd_budget > 0} { catch {after $::__wd_budget ::__wd_fire} ::__wd_token }
}

## ---------------------------------------------------------------------------
## A modal dialog nobody is there to answer (issue 1919)
## ---------------------------------------------------------------------------
## `xschem place_text`, `xschem add_image`, a `saveas` that cannot write and
## their kin open a Tk dialog and wait in the event loop until a person answers
## it. Under --nogui the dialog cannot open and the command returns at once. On
## a display the same row sat in `tkwait` until its driver's timeout: a stall
## with no bound, which read as "the suite does not finish under load"
## (test_placement_preview_doors, test_paste_modify_flag_0244 and
## test_raw_read_dispatch; item 14 of issue 1915).
##
##     test_dialog_answer <buttons> <script> ?bound_ms?
##
## evaluates <script> in the caller's frame. Meanwhile a poll, which runs in
## the event loop the dialog itself runs, waits until one of <buttons> (widget
## paths: the button a person would press in each dialog the script may open,
## Cancel or OK) is on the screen and invokes it. A button is pressed only once
## it has been viewable at two polls in a row, so a dialog still waiting to
## become visible is left to finish that; and the poll goes on pressing for as
## long as a button is on the screen, because Tk's stock file dialog can be
## answered before it has started its own wait and that answer is then lost.
## The wait ends as soon as the button is there; <bound_ms> is the most the
## whole of <script> may last. The answer is a list
## {outcome milliseconds presses}:
##   answered   a dialog appeared and its button was pressed
##   nodialog   <script> returned and no dialog had appeared (--nogui, or a
##              command that opens none)
##   timeout    <script> had not returned within the bound: no button became
##              viewable, or pressing it did not end the dialog. The poll
##              destroys the toplevels the buttons live in so that <script>
##              can return: a stall with a name, for the row to assert on.
##              The list then has a FOURTH element: what was on the screen
##              instead, one {path title text} for each toplevel that is
##              viewable at the bound and was not there when the call began
##              (text: the first words a label or message in it shows).
##              Those are taken down as well, so the bound holds for a dialog
##              that came up under a name nobody gave: the alert the product
##              raised where the row expected none is the case this helper is
##              most wanted for, and until this was done the script went on
##              waiting on it and `timeout` was never delivered. A window of
##              the editor (a toplevel with a `.drw` canvas) is named and left
##              standing: taking one down behind the engine's back is not a
##              way out of a stall. And the poll goes on as long as <script>
##              has not returned, taking down what comes up next.
##              What this cannot end: a wait on a variable that nothing sets
##              and that hangs on no window (Tk's own boxes are released by
##              their variables below). The suite watchdog is the bound then.
## An error of <script> is raised again once the poll is cancelled.
proc test_dialog_answer {buttons script {bound_ms 120000}} {
  if {![info exists ::__dlga_n]} { set ::__dlga_n 0 }
  set tok [incr ::__dlga_n]
  set ::__dlga_state($tok) nodialog
  set ::__dlga_hits($tok)  0
  set ::__dlga_seen($tok)  {}
  set ::__dlga_t0($tok)    [clock milliseconds]
  set ::__dlga_tops($tok)  [__dlga_toplevels]
  set ::__dlga_found($tok) {}
  set ::__dlga_timer($tok) [after 50 [list __dlga_poll $tok $buttons $bound_ms]]
  set rc [catch {uplevel 1 $script} res opts]
  catch {after cancel $::__dlga_timer($tok)}
  set out [list $::__dlga_state($tok) \
                [expr {[clock milliseconds] - $::__dlga_t0($tok)}] $::__dlga_hits($tok)]
  if {$::__dlga_state($tok) eq {timeout}} { lappend out $::__dlga_found($tok) }
  foreach a {state hits seen t0 timer tops found} { unset -nocomplain ::__dlga_${a}($tok) }
  if {$rc == 1} { return -options $opts $res }
  return $out
}
## every toplevel of the application but the main window, menus included
proc __dlga_toplevels {} {
  set out {}
  if {![llength [info commands winfo]]} { return $out }
  set todo [list .]
  while {[llength $todo]} {
    set w [lindex $todo 0]
    set todo [lrange $todo 1 end]
    foreach c [winfo children $w] {
      if {[winfo toplevel $c] eq $c} { lappend out $c }
      lappend todo $c
    }
  }
  return $out
}
## {path title text} of one toplevel: its title and the first words it shows
proc __dlga_describe {t} {
  set title {}
  catch {set title [wm title $t]}
  set text {}
  set todo [winfo children $t]
  while {[llength $todo] && $text eq {}} {
    set w [lindex $todo 0]
    set todo [concat [lrange $todo 1 end] [winfo children $w]]
    if {[winfo class $w] in {Label Message TLabel}} {
      catch {set text [string range [string trim [$w cget -text]] 0 59]}
    }
  }
  return [list $t $title $text]
}
proc __dlga_poll {tok buttons bound_ms} {
  if {![info exists ::__dlga_state($tok)]} { return }
  if {[clock milliseconds] - $::__dlga_t0($tok) >= $bound_ms} {
    set ::__dlga_state($tok) timeout
    ## what is on the screen that was not there when the call began: named
    ## first, then taken down (a window of the editor is named and left)
    foreach t [__dlga_toplevels] {
      if {[lsearch -exact $::__dlga_tops($tok) $t] >= 0} continue
      if {![winfo exists $t] || ![winfo viewable $t]} continue
      set d [__dlga_describe $t]
      if {[lsearch -exact $::__dlga_found($tok) $d] < 0} { lappend ::__dlga_found($tok) $d }
      if {[winfo exists $t.drw]} continue
      catch {destroy $t}
    }
    foreach b $buttons { catch {destroy .[lindex [split $b .] 1]} }
    ## Tk's stock file dialog waits on this variable, not on its window, and
    ## its message box and tk_dialog on this one.
    catch {set ::tk::Priv(selectFilePath) {}}
    catch {set ::tk::Priv(button) {}}
    ## (taking a window down may have let the script return: then it is over)
    if {![info exists ::__dlga_state($tok)]} { return }
    set ::__dlga_timer($tok) [after 50 [list __dlga_poll $tok $buttons $bound_ms]]
    return
  }
  set now {}
  if {[llength [info commands winfo]]} {
    foreach b $buttons {
      if {[winfo exists $b] && [winfo viewable $b]} { set now $b ; break }
    }
  }
  if {$now ne {} && $now eq $::__dlga_seen($tok)} {
    set ::__dlga_state($tok) answered
    incr ::__dlga_hits($tok)
    catch {$now invoke}
    ## (a button whose command ran an event loop of its own may have let the
    ## script return meanwhile: then this poll is over)
    if {![info exists ::__dlga_state($tok)]} { return }
  }
  set ::__dlga_seen($tok) $now
  set ::__dlga_timer($tok) [after 50 [list __dlga_poll $tok $buttons $bound_ms]]
}

## ---------------------------------------------------------------------------
## Where the keyboard is, for a row that expects it in ONE widget (issue 2370)
## ---------------------------------------------------------------------------
## After a top-level is made, mapped, raised or closed, a box is answered or a
## grab is let go, the window manager hands the keyboard over in its own time:
## for a moment the keyboard is in no window of xschem, or still in the window
## it comes from. A row that reads `[focus]` straight after an `update` reads
## that moment, and on a loaded machine it is red although the program is right.
##
##     test_keyboard_where <widget> ?bound_ms?
##
## is how such a row reads the keyboard. Given the widget the row EXPECTS, it
## waits until the keyboard is there, <bound_ms> at most, and answers where the
## keyboard IS at the end of the wait: <widget> when the keyboard came,
## otherwise the widget that has it, or the empty string when no window of this
## xschem has it. So a keyboard that stays elsewhere is read as elsewhere, after
## the bound, and the row is red as it was:
##
##     check {the report takes the keyboard} [test_keyboard_where .chksave.t] .chksave.t
##
##   * It asks and never gives: it makes no call that moves the keyboard or
##     raises a window. A row that wants the keyboard somewhere says so itself
##     (`focus -force`) before it reads.
##   * With the keyboard already there the answer comes at once and the event
##     loop is not entered.
##   * Otherwise it waits in the event loop, on a timer of its own that is gone
##     when it returns, so the product's timers and the suite watchdog above run
##     meanwhile. The bound is the helper's own; the watchdog is not touched.
##     What is run inside the wait can hold it longer than its bound: a handler
##     that waits itself (a box that stands, a `vwait` of the product) is waited
##     out first, and one that never returns is ended by the watchdog alone.
##   * A wait of a second or more is said, in one line `note: ...` with the
##     widget and the time, so that a slow hand-over shows in a suite's output
##     without a red.
##   * With no display (--nogui: `focus` is no command there) there is no
##     keyboard to wait for: the answer is the empty string, at once, no error.
##   * The widget must be named: an empty name is an error. A row that expects
##     the keyboard in NO window, that says the keyboard did not move, or that
##     compares a reading before with a reading after is not read through this
##     helper as it stands, because a wait for one widget lets a keyboard pass
##     that went away and came back within the bound. A line of the Command
##     window that a late hand-over writes (`window <n> activated: <name>`) is
##     not this helper's either. doc/claude/TEST_LESSONS.md, section 3, has
##     both; the helper's own rows are tests/headless/test_keyboard_where_2370.tcl.
##
##     test_keyboard_first <widget> ?bound_ms? ?from?
##
## is the reading for the moment after the PRODUCT moved the keyboard: a window
## has gone and the keyboard is given back (a box answered, a small window
## closed), a window has come and takes it (a form with its field, a box with
## its button, a new window's canvas), or the pointer came back onto a canvas.
## There a keyboard that goes somewhere else first must stay red, because a key
## typed meanwhile lands there. It waits, bounded as above, only while NO window
## of this xschem has the keyboard, and answers the FIRST widget it reads,
## right or wrong, at once: <widget> is what the row expects and what the
## `note:` line names, not what is waited for.
##
## <from> is the widget the keyboard was in BEFORE the product's action, for a
## moment where no window has gone: until a window that comes is on the screen
## the keyboard still reads in the widget it comes from. With <from> the helper
## waits through that widget as it waits through "no window": a keyboard that
## is late and still reads there is waited for, one that lands in a third
## widget is answered at once, one that never leaves is answered at the bound,
## as <from>. Without it nothing is waited through but "no window". Everything
## else is as above.
##
##     check {the keyboard is back in the list} [test_keyboard_first .libmgr.pw.lib.lb] .libmgr.pw.lib.lb
##     set was [focus] ; <the form is opened> ; check {its field has the keyboard} [test_keyboard_first $e 4000 $was] $e
proc test_keyboard_where {want {bound_ms 4000}} { return [__kbdw_wait where $want $bound_ms {}] }
proc test_keyboard_first {want {bound_ms 4000} {from {}}} { return [__kbdw_wait first $want $bound_ms $from] }
proc __kbdw_wait {how want bound_ms from} {
  if {$want eq {}} {
    error "test_keyboard_$how: name the widget the row expects (an empty name is not waited for)"
  }
  if {![llength [info commands focus]]} { return {} }
  if {![info exists ::__kbdw_n]} { set ::__kbdw_n 0 }
  set tick ::__kbdw_tick([incr ::__kbdw_n])
  set t0 [clock milliseconds]
  while 1 {
    set at {}
    catch {set at [focus -displayof .]}
    set dt [expr {[clock milliseconds] - $t0}]
    if {$at eq $want || ($how eq {first} && $at ne {} && $at ne $from) || $dt >= $bound_ms} { break }
    set $tick 0
    after 50 [list set $tick 1]
    vwait $tick
  }
  unset -nocomplain $tick
  if {$dt >= 1000} {
    puts "note: test_keyboard_$how waited $dt ms for the keyboard in $want (it is in [expr {$at eq {} ? {no window of this xschem} : $at}])"
  }
  return $at
}

## ---------------------------------------------------------------------------
## Whose HOME is this? (outsider fixes batch, DECISIONS.md D9 and D10)
## ---------------------------------------------------------------------------
## Every xschem start reads and writes $HOME/.xschem -- the clipboard, same-named
## netlists under simulations/, window geometry -- BEFORE a suite's first line
## runs, so nothing in this file can redirect those writes (measured in the S2a
## redirect study: a Tcl-side redirect still clobbered the real clipboard). The
## drivers therefore switch HOME for the whole run (`t1_arm_home` in
## tests/test_utility.tcl, tests/headless/test_home.sh for the shell drivers).
## What is left is the bare command no driver wraps,
##
##     ./src/xschem --nogui --pipe -q --nolog --script tests/headless/<t>.tcl
##
## and D9 settles it by POINTING, not by re-exec'ing: an un-armed suite says, once,
## on stderr, that it is using the tester's real HOME and which command would not.
##
## ⚠ THE LINE MUST NEVER BE COUNTED. Every reader that sees it -- T1's
## summarize_all (`FAIL$`, `GOLD?$`, `RESULT?$`, `^FATAL`), tests/banner_rule.tcl,
## run_suites.sh and full_audit.sh's classifier EREs -- keys on a column-0 or an
## end-of-line shape, so it starts with `note:` and ends with the fixed word `one`
## whatever the suite is called. test_scratch_home_note.tcl holds both ends of it
## against those readers' own patterns.

## Is this run under a test home the harness armed? Exactly D9's rule:
##   * HOME's basename is `xschem-test-home.<pid>.<suffix>` (the one contract
##     regex: t1_home_pattern in tests/test_utility.tcl, _TH_NAME_RE in
##     tests/headless/test_home.sh) AND
##     XSCHEM_TEST_REAL_HOME is set (a driver's throwaway, or a nested run inside
##     one), OR
##   * XSCHEM_TEST_HOME is set -- `real` or a custom directory, the D6 opt-out,
##     whose driver prints its own banner on every run.
## An empty value counts as unset, the way the shell drivers read `${VAR:-}`.
proc __scratch_env {name} {
  if {[info exists ::env($name)]} { return $::env($name) }
  return {}
}
proc __scratch_home_armed {} {
  if {[__scratch_env XSCHEM_TEST_HOME] ne {}} { return 1 }
  set h [__scratch_env HOME]
  if {$h ne {} && [__scratch_env XSCHEM_TEST_REAL_HOME] ne {} &&
      [regexp {^xschem-test-home\.[0-9]+\.[A-Za-z0-9]+$} [file tail $h]]} { return 1 }
  return 0
}

## The tester's REAL home, for READ-ONLY fixture lookups (D10): the fork ngspice
## under ~/dev, the mixed-signal reference artifacts under ~/.xschem/simulations.
## Under a driver HOME is a throwaway that holds none of them, so a suite that
## looked there would lose those rows without a word -- measured, 76 checks
## becoming 70 in test_ase_converge_1459, still ALL PASS.
##
## ⚠ READ-ONLY. Nothing may be written under the path this returns. A suite that
## wants somewhere to write uses `test_scratch`; a suite that wants a config
## copies the file OUT of here into its own scratch.
##
## XSCHEM_TEST_REAL_HOME is honoured only as what D5 says it is -- an absolute,
## existing directory. Anything else (a stray `=1` in someone's shell) falls back
## to HOME, and the rows that then find nothing say so through their `skip:` line,
## which names the path they looked in.
proc test_real_home {} {
  set r [__scratch_env XSCHEM_TEST_REAL_HOME]
  if {$r ne {} && [file pathtype $r] eq {absolute} && [file isdirectory $r]} {
    return $r
  }
  return [__scratch_env HOME]
}

## ===========================================================================
## THE COMMITTED CORPUS, FOR A CHECKOUT THAT MAY HAVE NO `.git` (issue 1485)
## ===========================================================================
##
## A GitHub "Download ZIP", a release tarball and `git archive` all produce a
## tree with NO `.git`. Nine suites listed their corpus with
##
##     catch {exec git -C $repo ls-files -- *.state} out
##
## and then walked `$out` -- which, when git fails, is git's ERROR TEXT. That
## text was used as a file path (`couldn't open "<repo>/fatal: not a git
## repository ..."`), as an empty list (a row silently measuring nothing), and
## as a dict to parse (`dict element in quotes followed by ":"`). Three of the
## nine DIED mid-run. MEASURED 2026-09-20 in a `git archive` export and in a
## clone with `.git` removed: nine suites red, identical in both shapes.
##
## ⚠ TWO RULES, AND THE SECOND IS THE ONE THAT WAS MISSING.
##
##   1. NEVER USE GIT'S OUTPUT WHEN GIT FAILED. `catch` returns the error text
##      in the same variable as the answer, so an unchecked status turns a
##      diagnostic into data. Check the status; git's stderr is never data.
##   2. A CORPUS LIST IS NOT A TRACKEDNESS QUESTION. Every one of those rows
##      wanted "the `.state` files of this checkout", and git was only the
##      cheapest way to enumerate them. So when git cannot answer, ENUMERATE
##      THE SAME FILES FROM THE FILESYSTEM: the export carries exactly the
##      tracked files, the corpus is identical, and coverage does not move.
##      Skipping would have made the stranger's run green by measuring less --
##      which is the failure this is meant to prevent, not a fix for it.
##
## A row that genuinely needs git (trackedness itself, a revision, a diff) is a
## different question: it reads `source` / `reason` below and prints its own
## `skip: <row> -- <why>` line. None of the nine needed to.
##
##   3. THE FILESYSTEM ARM IS A SUPERSET OF THE INDEX, SO A ROW THAT READS IT
##      MUST BE A BOUND, NOT AN EQUALITY. `git ls-files` answers "what is
##      tracked" and is blind to a file the tester made; the walk is not. So a
##      row that asserted `tracked == 104` went red the moment somebody saved a
##      variant of a shipped bench -- ordinary first use of this branch.
##      MEASURED 2026-09-20 (fix round): one copied `.state` reddens
##      `test_ase_variant_1470` ST1 and `test_ase_simwin_variant_1471` ST1; a
##      copied `test_nmos` bench reddens `test_ase_predeck_1439` RD10 and
##      `test_ase_options_1437` DL5. All four are now floors, as
##      `test_ase_core` CP1/CP7 and `test_ase_trnoise_1466` NC1 always were.
##      Their SHAPE halves (`bad` empty, `0 bare`, the option-name set, the
##      controls) stay exact: a 105th file still has to round-trip.
##
## Usage:
##     set c [test_corpus_files $repo *.state]
##     foreach f [dict get $c files] { ... }          ;# ABSOLUTE paths, sorted
##
## Returns a dict:
##     files    absolute paths of the matching files, sorted, deduplicated
##     source   `git` (git answered for THIS checkout) or `fs`
##     reason   {} when the answer is unqualified; a one-line human reason when
##              the corpus came from the filesystem, or when git answered for
##              this checkout and listed NOTHING
##     skipped  repo-relative directories the walk could not read or would not
##              follow ({} on the git arm) -- an incomplete answer must SAY so
##
## `pattern` is matched with `string match` against the repo-relative path, so
## `*.state` matches at any depth exactly as git's pathspec does.
##
## ⚠ THE WALK IS AN APPROXIMATION OF THE INDEX IN BOTH DIRECTIONS, AND BOTH
## DIRECTIONS ARE ANNOUNCED RATHER THAN ASSUMED AWAY:
##   * it sees UNTRACKED files git would not list (rule 3 above);
##   * it does not descend a symlinked directory, where git's index does not
##     care that a tracked directory has since become one, and it cannot read a
##     directory the tester has no permission for. Both are counted into
##     `skipped` and named in the `note:` line, so a short corpus is never
##     silent. It never RAISES on either: a corpus read that can die is the
##     failure shape this whole section exists to remove (MEASURED: one
##     `chmod 000` directory anywhere in the tree used to kill three suites
##     outright, with no verdict at all).
##   * it enumerates dot-files and dot-directories, skipping only `.git` and
##     `.scratch` (a suite's own throwaway `.state` files, which git never
##     listed either) BY NAME. `glob *` alone matched no dot-basename at all,
##     so `*.gitignore`, `*.spiceinit` and `.github/*` answered ZERO on the fs
##     arm against 8, 5 and 2 on the git arm -- silent, and wrong for the next
##     caller rather than for today's.

proc __corpus_walk {dir rel pattern accName skipName} {
  upvar 1 $accName acc $skipName skipped
  ## `glob -nocomplain` suppresses "no matches", NOT "permission denied" -- so
  ## both globs are caught. An unreadable directory is a skip, never a raise.
  if {[catch {glob -nocomplain -directory $dir -tails -types {f l} -- * .*} ents]} {
    lappend skipped [expr {$rel eq {} ? {.} : $rel}]
    return
  }
  foreach e [lsort $ents] {
    if {$e eq {.} || $e eq {..}} { continue }
    set r [expr {$rel eq {} ? $e : "$rel/$e"}]
    if {[string match $pattern $r]} { lappend acc [file join $dir $e] }
  }
  if {[catch {glob -nocomplain -directory $dir -tails -types d -- * .*} dirs]} {
    lappend skipped [expr {$rel eq {} ? {.} : $rel}]
    return
  }
  foreach e [lsort $dirs] {
    if {$e eq {.} || $e eq {..}} { continue }
    if {$e eq {.git} || $e eq {.scratch}} { continue }
    set sub [file join $dir $e]
    set r [expr {$rel eq {} ? $e : "$rel/$e"}]
    ## `file type` does not follow the last component, so a symlinked directory
    ## is recognised here. It is not descended into (a loop-safe walk would need
    ## a visited-inode set, and git does not follow one either) -- it is COUNTED.
    if {[catch {file type $sub} ty]} { lappend skipped $r ; continue }
    if {$ty eq {link}} { lappend skipped $r ; continue }
    __corpus_walk $sub $r $pattern acc skipped
  }
}

## Is `$a` the same directory as `$b`? Compared by normalized name first and by
## device+inode second, because git prints a physical path and the suite's
## `$repo` may reach the same directory through a symlink. On any doubt the
## caller must fall to the filesystem arm: a wrong `fs` costs a superset and a
## printed note, a wrong `git` costs a silently TRUNCATED corpus.
proc __corpus_same_dir {a b} {
  if {[file normalize $a] eq [file normalize $b]} { return 1 }
  if {[catch {file stat $a sa}] || [catch {file stat $b sb}]} { return 0 }
  return [expr {$sa(dev) == $sb(dev) && $sa(ino) == $sb(ino)}]
}

## WHICH REPOSITORY IS GIT ANSWERING ABOUT? Cached per repo; one bounded exec.
##
##   self   `$repo` is the root of a git checkout -- git's answer is about the
##          files in front of us, and is authoritative even when it is EMPTY.
##   other  git works here but its toplevel is somebody ELSE's: an export
##          unpacked inside a tracked `~/src`, a dotfiles repo, a workspace
##          under version control, or a GIT_DIR/GIT_WORK_TREE exported by a
##          hook, `git bisect run` or `rebase --exec`. Its list is that
##          repository's, not this tree's -- and MEASURED 2026-09-20, an outer
##          repo that had added only `export/sky130A` made `ls-files` answer
##          50 of 104 files at exit 0, with nothing saying so.
##   none   git cannot answer at all: no `.git` (the ZIP/tarball/`git archive`
##          shape this section is about), git not installed, or a refusal such
##          as `fatal: detected dubious ownership`.
##
## ⚠ `self` IS WHAT KEEPS AN EMPTY ANSWER HONEST. Falling back to the
## filesystem on "git listed nothing" conflates the inner-repo shape with a
## real defect -- the corpus having stopped being tracked. MEASURED: in a built
## clone, `git rm --cached -- '*.state'` used to give ALL PASS on all nine
## suites, every row whose name says "tracked" passing by measuring untracked
## files. It now leaves the list empty, the rows red, and the note says why.
proc __corpus_git_scope {repo} {
  if {[info exists ::__corpus_scope($repo)]} { return $::__corpus_scope($repo) }
  set pre [__corpus_git_pre]
  set top {}
  set r none
  if {![catch {exec {*}$pre git -C $repo rev-parse --show-toplevel 2>/dev/null} top]} {
    set top [string trim $top]
    if {$top ne {}} {
      set r [expr {[__corpus_same_dir $top $repo] ? {self} : {other}}]
    }
  }
  set ::__corpus_scope($repo) $r
  return $r
}

## `timeout git ...` when coreutils is there, plain `git ...` when it is not --
## a bound on the one blocking `exec` here (a suite's own watchdog cannot fire
## inside one: test_suite_watchdog_1403 row W13). Resolved ONCE, and never
## assumed: if `timeout` were missing and the prefix were used anyway, EVERY
## call would fail and a perfectly good checkout would silently drop to the
## filesystem arm.
proc __corpus_git_pre {} {
  if {![info exists ::__corpus_timeout_pre]} {
    set ::__corpus_timeout_pre {}
    set t {}
    catch {set t [auto_execok timeout]}
    if {[llength $t]} { set ::__corpus_timeout_pre [concat $t [list 60]] }
  }
  return $::__corpus_timeout_pre
}

proc test_corpus_files {repo pattern} {
  set reason {}
  set pre [__corpus_git_pre]
  set scope [__corpus_git_scope $repo]
  if {$scope eq {self}} {
    ## stderr goes to /dev/null on the measuring call, for two reasons: Tcl's
    ## `exec` raises on ANY stderr output even at exit 0 (a git warning would
    ## otherwise look like a failure), and git's complaint must not be able to
    ## reach $gitout at all. The reason string below is a SECOND, separate call
    ## whose output is used only as human text -- the same shape issue_stamp.tcl
    ## uses in `git_in`.
    set gitout {}
    if {![catch {exec {*}$pre git -C $repo ls-files -- $pattern 2>/dev/null} gitout]} {
      set files {}
      foreach rel [split $gitout "\n"] {
        if {[string trim $rel] eq {}} { continue }
        lappend files [file join $repo $rel]
      }
      ## `-unique`, because an unmerged index prints a conflicted path once per
      ## stage and a corpus is a set.
      set files [lsort -unique $files]
      ## AUTHORITATIVE, INCLUDING WHEN IT IS EMPTY -- see __corpus_git_scope.
      if {![llength $files]} {
        set reason "git tracks this checkout and lists NO file matching\
 $pattern -- the corpus is not tracked here"
      }
      return [dict create files $files source git reason $reason skipped {}]
    }
    ## git FAILED although this IS a checkout. Whatever came back is a
    ## complaint, not a file list, and it is dropped on the floor.
    set why {}
    catch {exec {*}$pre git -C $repo ls-files -- $pattern 2>@1} why
    set first [lindex [split [string trim $why] "\n"] 0]
    set reason "git could not list $repo ($first)"
  } elseif {$scope eq {other}} {
    set reason "$repo is not a git checkout of its own -- git here answers for\
 an enclosing repository, so its list would be that repository's, not this\
 tree's"
  } elseif {![file exists [file join $repo .git]]} {
    set reason "no .git in $repo -- a ZIP download, a release tarball or a\
 git archive export has none"
  } else {
    set why {}
    catch {exec {*}$pre git -C $repo rev-parse --show-toplevel 2>@1} why
    set first [lindex [split [string trim $why] "\n"] 0]
    set reason "git could not answer for $repo ($first)"
  }
  set files {}
  set skipped {}
  __corpus_walk $repo {} $pattern files skipped
  return [dict create files [lsort -unique $files] source fs reason $reason \
                      skipped $skipped]
}

## The note a suite prints when the corpus needs qualifying: it came from the
## filesystem rather than git, or the walk could not read part of the tree, or
## git answered for this checkout and listed nothing. Coverage is unchanged on
## the ordinary fallback, so this is a `note:` and not a `skip:` -- but the run
## must still SAY where its corpus came from, or a reader cannot tell an export
## apart from a checkout whose corpus has gone missing.
##
## ⚠ THE PREFIX IS LOAD-BEARING. `run_suites.sh` echoes `^note: corpus-source`
## under a suite's verdict beside its `skip:` lines, because a PASS in an export
## otherwise reads exactly like a PASS in a clone through the one command this
## project documents (D13.11's argument, applied to provenance). It cannot be a
## bare `note:`: `test_ase_core` has a `note` proc of its own and prints 17
## diagnostic lines with that prefix.
proc test_corpus_note {c {what corpus}} {
  set reason {}
  catch {set reason [dict get $c reason]}
  set skipped {}
  catch {set skipped [dict get $c skipped]}
  if {$reason eq {} && ![llength $skipped]} { return }
  set n [llength [dict get $c files]]
  set tail {}
  if {[llength $skipped]} {
    set tail ", [llength $skipped] director[expr {[llength $skipped] == 1 ?\
 {y} : {ies}}] not read or not followed ([join [lrange $skipped 0 2] {, }])"
  }
  catch {
    if {[dict get $c source] eq {git}} {
      puts "note: corpus-source -- $what came from git, and git lists NOTHING:\
 $reason"
    } else {
      puts "note: corpus-source -- $what listed from the filesystem, not git:\
 $reason -- $n file(s) found$tail"
    }
    flush stdout
  }
}

## The one line, once per process however many times this file is sourced.
if {![info exists ::__scratch_home_noted]} {
  set ::__scratch_home_noted 1
  if {![__scratch_home_armed]} {
    set __n [file rootname $::__wd_suite]
    if {$__n eq {}} { set __n <suite> }
    catch {
      ::__wd_real_puts stderr "note: this suite is using your real HOME;\
 tests/headless/run_suites.sh $__n gives it a throwaway one"
      flush stderr
    }
    unset __n
  }
}
