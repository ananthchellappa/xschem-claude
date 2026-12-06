# tests/headless/sim_kind.tcl -- WHICH KIND OF SIMULATOR IS `ngspice` ON PATH
# (issue 1920). Sourced by a suite; it is not one.
#
# Since 2026-12-05 the command `ngspice` on the development machine is the
# user's own build, and the distribution's 45.2 is still installed beside it.
# The two differ in two ways a row can depend on:
#
#   the `show` printer   sound on the user's build (a PWL list is printed under
#                        `pwl` only), unsound on 45.2 (the list is printed again
#                        under every other waveform keyword). The product asks
#                        for device numbers with one dump on a sound printer
#                        (shape `d` of ase::op_save_tier) and with one request
#                        per number otherwise (shape `c`).
#   a deck with no seed  draws the same values on every run on the user's build
#                        (its start-up stream is seeded from a fixed value) and
#                        new values on every run on 45.2 (seeded from the
#                        process id).
#
# A row whose expectation depends on either asks HERE, so that it passes with
# either simulator first on PATH and says which kind it ran on. The answers are
# measured with decks of this file's own, run by the simulator directly: no
# proc of the product is called, so a row that compares the product's choice
# with one of these answers compares two measurements, not the product with
# itself.
#
#   sim_kind_bin                the resolved command (a list), or {}
#   sim_kind_banner             its `ngspice-<version>` word, or {}
#   sim_kind_show <dir>         sound | unsound | NORUN:<why>
#   sim_kind_unseeded <dir>     repeats | afresh | NORUN:<why>
#   sim_kind_draw <dir> <line>  one draw of a Gaussian resistor under the deck
#                               line given (a seed option, or {}), or NOVALUE
#   sim_kind_run <dir> <name> <text>
#                               one batch run of a deck of the caller's, started
#                               in <dir>; answers what the simulator printed
#
# <dir> is a scratch directory of the caller. Each answer is measured once per
# process and remembered.
#
# EVERY START OF THE SIMULATOR IS BOUNDED FROM OUTSIDE, the one that asks for
# its version included: `exec` blocks, and the watchdog of scratch.tcl fires
# only in the event loop, so a simulator that never returns would hang the
# suite with no named outcome. ::sim_kind_bound is the bound in seconds; row K5
# of test_ase_real_sim_1920 shortens it to show a start being given up.

array set ::sim_kind_memo {}
set ::sim_kind_bound 120

proc sim_kind_bin {} { return [auto_execok ngspice] }

## The words that bound one start, or {} where there is no `timeout` command.
proc sim_kind_bounded {} {
  if {[auto_execok timeout] eq {}} { return {} }
  return [list timeout $::sim_kind_bound]
}

proc sim_kind_banner {} {
  if {[info exists ::sim_kind_memo(banner)]} { return $::sim_kind_memo(banner) }
  set w {}
  set ng [sim_kind_bin]
  if {$ng ne {}} {
    set out {}
    catch {exec env -u DISPLAY {*}[sim_kind_bounded] {*}$ng --version </dev/null 2>@1} out
    regexp {ngspice-[^\s:]+} $out w
  }
  set ::sim_kind_memo(banner) $w
  return $w
}

# One batch run of a deck written into $dir, started IN $dir: ngspice folds the
# whole path of a `show >` redirect to lower case, so the dump is named by a
# lower-case file name relative to the directory the simulator starts in.
proc sim_kind_run {dir name text} {
  set ng [sim_kind_bin]
  if {$ng eq {}} { return -code error "no ngspice on PATH" }
  file mkdir $dir
  set f [file join $dir $name]
  set fd [open $f w] ; puts -nonewline $fd $text ; close $fd
  set out {}
  catch {exec env -u DISPLAY {*}[sim_kind_bounded] sh -c {cd "$1" && shift && exec "$@"} sh $dir \
           {*}$ng -b $name </dev/null 2>@1} out
  return $out
}

proc sim_kind_show {dir} {
  if {[info exists ::sim_kind_memo(show)]} { return $::sim_kind_memo(show) }
  set ans NORUN:unread
  if {[catch {
    set dump [file join $dir simkind_show.txt]
    file delete -force $dump
    sim_kind_run $dir simkind_show.sp "* sim_kind: the show printer\nvpw pw 0\
 pwl 0 0 1u 1 2u 0\nrpw pw 0 1k\n.control\nop\nset altshow\nshow all >\
 simkind_show.txt\n.endc\n.end\n"
    if {![file isfile $dump]} {
      set ans NORUN:nodump
    } else {
      set fd [open $dump r] ; set body [read $fd] ; close $fd
      ## the PWL list itself must be there, or the deck did not run as written
      set pwl [regexp -all -line {^\s+pwl\s+=\s+[-+0-9.eE]+\s*$} $body]
      set others 0
      foreach k {pulse sin exp sffm am} {
        incr others [regexp -all -line "^\\s+$k\\s+=\\s+\[-+0-9.eE\]*\[0-9\]\[-+0-9.eE\]*\\s*\$" $body]
      }
      if {$pwl < 1} {
        set ans NORUN:nopwl
      } elseif {$others == 0} {
        set ans sound
      } else {
        set ans unsound
      }
    }
  } err]} { set ans "NORUN:$err" }
  set ::sim_kind_memo(show) $ans
  return $ans
}

proc sim_kind_draw {dir seedline} {
  if {[catch {
    set out [sim_kind_run $dir simkind_draw.sp "* sim_kind: one draw\n.param\
 rv=agauss(1000,100,1)\nr1 a 0 {rv}\nv1 a 0 1\n$seedline\n.control\nop\nprint\
 @r1\[resistance\]\n.endc\n.end\n"]
  }]} { return NOVALUE }
  if {[regexp {@r1\[resistance\]\s*=\s*(\S+)} $out -> v]} { return $v }
  return NOVALUE
}

proc sim_kind_unseeded {dir} {
  if {[info exists ::sim_kind_memo(unseeded)]} { return $::sim_kind_memo(unseeded) }
  set a [sim_kind_draw $dir {}]
  set b [sim_kind_draw $dir {}]
  if {$a eq {NOVALUE} || $b eq {NOVALUE}} {
    set ans NORUN:novalue
  } elseif {$a eq $b} {
    set ans repeats
  } else {
    set ans afresh
  }
  set ::sim_kind_memo(unseeded) $ans
  return $ans
}
