# tests/headless/test_ase_real_sim_1920.tcl -- ISSUE 1920: WHAT ASE-L DOES AND
# SAYS WITH THE SIMULATOR THAT IS INSTALLED, ON REAL RUNS.
#
# ============================================================================
# WHAT WENT WRONG
# ============================================================================
# On 2026-12-05 the command `ngspice` on the development machine became the
# user's own build; until then it was the distribution's 45.2, which is still
# installed. The two differ in two ways ASE-L meets:
#
#   1. The user's build has a sound `show` printer, so ase::op_save_tier asks
#      for device operating-point numbers with ONE dump beside the results file
#      (shape `d`) instead of one request per number (shape `c`). That is now
#      the road every run of the user takes, and no registered row drove it on
#      a real simulator: the dump's own suite, test_op_dump_altshow, uses a
#      stand-in and was in no list, and the rows of test_ase_optier_0963 that
#      ran unforced expected shape `c`.
#   2. The user's build seeds its start-up random stream from a fixed value, so
#      a deck with no seed draws the same values on every run; 45.2 seeds from
#      the process id and draws afresh. A campaign with no seed was told its
#      draws "will differ the next time it is run", which is untrue on the
#      user's own simulator: there every point draws the same values.
#
# ============================================================================
# THE ROWS
# ============================================================================
#   K   which kind the installed simulator is, measured by decks of
#       tests/headless/sim_kind.tcl (no proc of the product), and that the
#       product's own probe and choice agree with it
#   D   the dump shape on a real run of one transistor two subcircuits deep:
#       the deck, the dump, the five numbers through the reader the annotation
#       uses, the same numbers as the per-device shape gives, read from the
#       dump and not from the results file, and the operating point's numbers
#       when a transient follows
#   BG  the same on the shipped bandgap bench: every number asked for is read,
#       and each is the number the per-device shape gives
#   NS  what a campaign with no seed is told, held against campaigns that are
#       run: what this kind of simulator draws with no seed, and the cure the
#       sentence names (a seed: each point its own draw, the same on every run)
#       and the Tran form's sentence about RTS noise and random sources on a
#       bench with no seed, held against a deck with such sources (NS5);
#       the same campaign on a bench whose own options carry the seed row, a
#       number (NS6) or `random` (NS7), and the campaign's seed over such a
#       row (NS8); the Tran form's sentence for an ordinary run, which carries
#       the seed ASE-L adds (NS9), and for `seed random` in the options (NS10),
#       each against runs through the product's own run path
#   K4, K5  the helper and this file about themselves: the reason bands D and
#       BG give for not running, and a simulator that never answers
#
# Every row passes with either simulator first on PATH and the K rows print
# which one it was. Bands D and BG need a sound printer: with 45.2 first on
# PATH they print one `skip:` line, because the product does not take the dump
# there (row K3 holds what it takes instead).
#
# WHAT THIS FILE DOES NOT MEASURE: no pixel (the Campaign form's label is read
# as text, row NS4), and no simulator but the one `ngspice` resolves to.
#
# Run: tests/headless/run_suites.sh [--nogui] test_ase_real_sim_1920
#      env "PATH=/usr/bin:/bin:$PATH" tests/headless/run_suites.sh --nogui test_ase_real_sim_1920
#      (the second puts the distribution's simulator first; quoted, because a
#      PATH may hold blanks)

set fail 0 ; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name" ; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL" ; incr fail }
}

set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
source [file join $here scratch.tcl]
source [file join $here sim_kind.tcl]
set scratch [test_scratch realsim1920]
## The bench of band BG is a sheet of the tree. Nothing here edits or saves it,
## and no autosave copy may appear beside it either.
set ::autosave_backup 0
## The simulator is the one on PATH, not an entry of whoever's registry.
test_sim_registry_isolate

## An absent proc answers NOPROC and a raise answers RAISED:<text>, so neither
## can satisfy a row that expects an empty answer.
proc r_ans {cmd args} {
  if {![llength [info commands $cmd]]} { return NOPROC }
  if {[catch {uplevel #0 [list $cmd {*}$args]} r]} { return "RAISED:$r" }
  return $r
}
proc r_slurp {path} {
  if {![file isfile $path]} { return {} }
  set fd [open $path r] ; set t [read $fd] ; close $fd
  return $t
}
proc r_finish {} {
  global fail npass
  catch {xschem raw clear}
  catch {ase::op_tier_force_set {}}
  catch {ase::sim_caps_clear}
  if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
    exit 0
  }
  puts "RESULT: $fail FAILED ($npass passed)"
  exit 1
}

## WHY BANDS D AND BG DO NOT RUN, or {} when they do. Three reasons and each in
## its own words: a kind that could not be measured is not an unsound printer
## (the line said so, beside a red K1).
proc r_dump_why {kshow scratch} {
  set who [sim_kind_banner]
  if {$who eq {}} { set who {the simulator on PATH} }
  if {$kshow eq {unsound}} {
    return "$who has an unsound `show` printer, so the product does not take the\
 dump with it; the rows run with a simulator whose printer is sound first on\
 PATH, which the user's own build is"
  }
  if {$kshow ne {sound}} {
    return "the `show` printer of $who could not be measured ($kshow), which row\
 K1 reports; what the product takes with it is not known"
  }
  if {[string tolower $scratch] ne $scratch || [regexp {\s} $scratch]} {
    return "the scratch directory $scratch has a capital letter or a blank in its\
 path, and the simulator folds the path of a `show >` redirect, so the product\
 keeps the per-device shape for a run directory there"
  }
  return {}
}
proc r_k4 {} {
  set u [r_dump_why unsound /a/b]
  set n [r_dump_why NORUN:nodump /a/b]
  return [list [string match {*has an unsound `show` printer*} $u] \
               [string match {*could not be measured (NORUN:nodump)*} $n] \
               [regexp -all {unsound} $n] \
               [string match {*a capital letter or a blank*} [r_dump_why sound /a/B]] \
               [r_dump_why sound /a/b]]
}

# ============================================================================
# ST. EVERY SENTENCE ABOUT A SEED, AGAINST THE TEXT OF THE DECK IT SPEAKS OF
# ============================================================================
# Item L of the second round. No simulator is started in this band. For each
# state (the campaign off, on with Seed 500, on with none; the seed row of
# the options absent, 7, random, 0; the sheet with no seed text, with a seed
# card, with a setseed in its own .control lines, with a setseed and a reset)
# the product renders the deck of an ordinary run and the decks of the
# campaign's first two points, and says its sentences: the Tran form's line
# and the campaign's note. st_oracle reads each deck as ngspice reads it, by
# the rules measured on both simulators (receipt L-fix.md of the batch
# left_1915: the first seed card that holds a whole number from 1 up, or the
# word random, is taken; a setseed inside .control decides what is drawn
# during the run unless a reset follows over a card that is taken). Each
# sentence is reduced to what it claims and the claim is held to the oracle.
proc st_nl {sheet} {
  set card {} ; set ctl {}
  switch -- $sheet {
    card  { set card {.option seed=42} }
    rcard { set card {.option seed=random} }
    sub   { set card ".subckt blk a b\n.option seed=42\nrx a b 1k\n.ends" }
    ss    { set ctl "setseed 42" }
    ssr   { set ctl "setseed 42\nreset" }
    rss   { set ctl "reset\nsetseed 42" }
    copt  { set ctl "option seed=42" }
    cdot  { set ctl ".option seed=42" }
    default {
      if {[string match {inc:*} $sheet]} { set card ".include [string range $sheet 4 end]" }
    }
  }
  set t "* seed\n"
  if {$card ne {}} { append t "$card\n" }
  append t ".param rv=agauss(1000,100,1)\nv1 in 0 dc 1\nr1 in out {rv}\nr2 out 0 1k\n"
  append t "vrnd rnd 0 dc 0 trrandom(2 1u 0 1 0)\nrrnd rnd 0 1k\nvrts rts 0 dc 0\nrrts rts 0 1k\n"
  if {$ctl ne {}} { append t ".control\n$ctl\n.endc\n" }
  append t ".end\n"
  return $t
}
set ST_ROW {type tran enabled 1 step 1u stop 2m noise {{src vrts func trnoise rtsam 5m rtscapt 18u rtsemt 30u}}}
proc st_state {opts sweep} {
  global scratch ST_ROW
  set st [ase::state_default]
  if {$sweep ne {}} { dict set st sweep $sweep }
  dict set st design [dict create lib zzlib cell stb view schematic]
  dict set st rundir [file join $scratch stband]
  dict set st simulator ngspice
  dict set st options $opts
  dict set st analyses [list $ST_ROW]
  return $st
}
## What ngspice takes from one deck: `{read run}`, the seed of what it draws
## while it reads the netlist and of what it draws during the run. Each is a
## number, `random`, `none` or (the second) `setseed`.
proc st_oracle {deck} {
  set card none ; set inctl 0 ; set ss 0 ; set rs 0
  foreach l [split $deck "\n"] {
    set tl [string trim $l]
    if {[string equal -nocase $tl .control]} { set inctl 1 ; continue }
    if {[string equal -nocase $tl .endc]} { set inctl 0 ; continue }
    if {$inctl} {
      if {[regexp -nocase {^setseed(\s|$)} $tl]} { set ss 1 }
      if {[regexp -nocase {^reset(\s|$)} $tl]} { set rs 1 }
      continue
    }
    if {$card eq {none} && [regexp -nocase {^\.opt\w*\s.*\mseed\s*=\s*(\S+)} $tl -> v]} {
      if {[string equal -nocase $v random]} {
        set card random
      } elseif {[regexp {^0*([1-9][0-9]*)$} $v -> d]} {
        set card $d
      }
    }
  }
  return [list $card [expr {$ss && (!$rs || $card eq {none}) ? {setseed} : $card}]]
}
## The seed lines of a deck outside .control, with the line each is on.
proc st_cards {deck} {
  set out {} ; set k 0 ; set inctl 0
  foreach l [split $deck "\n"] {
    incr k
    set tl [string trim $l]
    if {[string equal -nocase $tl .control]} { set inctl 1 }
    if {[string equal -nocase $tl .endc]} { set inctl 0 }
    if {!$inctl && [regexp -nocase {^\.opt\w*\s.*\mseed\s*=} $tl]} { lappend out "$k:$tl" }
  }
  return $out
}
## What the Tran form's line claims about an ordinary run, and what its second
## sentence claims about the campaign's first two points. `rowv` is the value
## of the seed row of the options, which "under the seed." speaks of.
proc st_form_claims {sentences rowv} {
  set t [join $sentences "\n"]
  set main UNSAID
  foreach {frag claim} [list \
    {exactly under the setseed of the sheet's own .control lines (setseed 42): what ngspice draws during the run follows that, whatever seed the deck carries; change it on the sheet.} setseed \
    {exactly under the seed the netlist itself sets (seed=42 on a card of the sheet)} 42 \
    {because the netlist itself sets seed to} random \
    {exactly under the seed ASE-L adds to the deck (seed=1)} 1 \
    {RTS noise repeats exactly under the seed.} $rowv \
    {because the bench's options set seed to random} random \
    {RTS noise is not seeded by this deck} none \
    {RTS noise repeats exactly under a seed (the Seed field} none] {
    if {[string first $frag $t] >= 0} { set main $claim ; break }
  }
  set pts -
  foreach {frag claim} {
    {The points of its campaign follow that setseed too} {setseed setseed}
    {carry the campaign's own seed instead (Seed 500 in} {500 501}
    {so its points carry the seed ASE-L adds, counted on from point to point (seed=1 at the first)} {1 2}
    {the note there says what its points draw} note
  } {
    if {[string first $frag $t] >= 0} { set pts $claim ; break }
  }
  return [list $main $pts]
}
## What the campaign's note claims the first two points carry (the seed of
## what is drawn while the netlist is read), and what its sentence about the
## sheet's setseed claims decides what is drawn during the run.
proc st_note_claims {notes} {
  set t [join $notes "\n"]
  set read UNSAID
  foreach {frag claim} {
    {seeded from 500; shard N is seeded 500+N} {500 501}
    {this campaign has no seed of its own, so ASE-L seeds its points from 1; shard N is seeded 1+N} {1 2}
    {the netlist itself sets seed to 42 on a card of the sheet, which every point's deck carries: what follows the seed is drawn the same} {42 42}
    {the bench's options set seed to 7, which every point's deck carries: what follows the seed is drawn the same} {7 7}
    {the bench's options set seed to random, which every point's deck carries: what follows the seed is drawn afresh} {random random}
    {the bench's own control lines seed the simulator themselves (setseed 42)} {none none}
    {this campaign has no seed, so nothing here seeds what the simulator draws for itself} {none none}
  } {
    if {[string first $frag $t] >= 0} { set read $claim ; break }
  }
  set run -
  foreach {frag claim} {
    {which no seed card reaches: what ngspice draws during the run (random sources, RTS noise) follows it and is the same at every point} setseed
    {ngspice takes the seed card of the deck again at every re-read} card
    {ngspice takes no seed card from the points' decks: every point draws alike under that setseed} setseed
  } {
    if {[string first $frag $t] >= 0} { set run $claim ; break }
  }
  return [list $read $run [expr {[string first {each point's deck carries the campaign's seed above it} $t] >= 0}]]
}
set ST_AX {{kind temp values {27 27}}}
set st_unsaid 0
foreach {ctag sweep} [list off {} seed500 [dict create enabled 1 seed 500 axes $ST_AX] noseed [dict create enabled 1 axes $ST_AX]] {
  foreach {otag opts rowv} {norow {} - row7 {{name seed value 7}} 7 rowrandom {{name seed value random}} random row0 {{name seed value 0}} 0} {
    foreach sheet {plain card ss ssr} {
      set nl [st_nl $sheet]
      set st [st_state $opts $sweep]
      set deck [r_ans ase::backend::ngspice::render_deck $st $nl]
      set o [st_oracle $deck]
      set rep [r_ans ase::stimuli_seed_report ngspice $st $ST_ROW $nl]
      set said NOREPORT
      catch {set said [dict get $rep sentences]}
      set fc [st_form_claims $said $rowv]
      set got [list $fc] ; set exp {}
      if {$ctag eq {off}} {
        set exp [list [list [lindex $o 1] -]]
      } else {
        set sd {}
        foreach i {0 1} {
          lappend sd [r_ans ase::backend::ngspice::render_deck [r_ans ase::campaign_shard_state ngspice $st $i $nl] $nl]
        }
        set o0 [st_oracle [lindex $sd 0]] ; set o1 [st_oracle [lindex $sd 1]]
        set runs [list [lindex $o0 1] [lindex $o1 1]]
        set reads [list [lindex $o0 0] [lindex $o1 0]]
        set pexp [expr {$runs in {{setseed setseed} {500 501} {1 2}} ? $runs : {note}}]
        set exp [list [list [lindex $o 1] $pexp]]
        set nc [st_note_claims [r_ans ase::campaign_notes ngspice $st $nl]]
        lappend got $nc
        ## the campaign's card stands above the sheet's exactly where the
        ## campaign has a Seed and the sheet has a card
        set above [expr {$ctag eq {seed500} && $sheet eq {card}}]
        lappend exp [list $reads \
          [expr {$sheet in {ss ssr} ? ([lindex $runs 0] eq {setseed} ? {setseed} : {card}) : {-}}] $above]
        if {$above} {
          lappend got [st_cards [lindex $sd 0]]
          lappend exp {{2:.options seed=500} {3:.option seed=42}}
        }
      }
      if {[string first UNSAID $got] >= 0} { incr st_unsaid }
      check "ST $ctag $otag $sheet: what the Tran form's line and the campaign's note claim is what ngspice takes from the text of the decks they speak of (ordinary deck: [lindex $o 0] while the netlist is read, [lindex $o 1] during the run)" \
        $got $exp
    }
  }
}
check {ST0 every state of the table was told a sentence the row knows: none fell through to a sentence the classifier has no claim for} \
  $st_unsaid 0

## STD -- THE DECKS OF A BENCH WHOSE SHEET HAS NO SEED TEXT. The deck of a point
## of a campaign with a Seed is what it was (the seed line in the place a row
## of the options has, nothing under the title); the deck of a point of a
## campaign with none differs from it by the value on that one line, and from
## a deck with no seed line by that one line.
proc std_deck {sheet sweep i} {
  set nl [st_nl $sheet]
  set st [st_state {} $sweep]
  return [split [r_ans ase::backend::ngspice::render_deck [r_ans ase::campaign_shard_state ngspice $st $i $nl] $nl] "\n"]
}
proc std_without {lines pat} {
  set out {}
  foreach l $lines { if {![regexp -nocase $pat $l]} { lappend out $l } }
  return $out
}
set SD_S0 [std_deck plain [dict create enabled 1 seed 500 axes $ST_AX] 0]
set SD_S1 [std_deck plain [dict create enabled 1 seed 500 axes $ST_AX] 1]
set SD_N0 [std_deck plain [dict create enabled 1 axes $ST_AX] 0]
set SD_N1 [std_deck plain [dict create enabled 1 axes $ST_AX] 1]
check {STD1 a sheet with no seed text: the deck of a point of a campaign with no Seed is the deck of that point under Seed 500 with the value on its one seed line changed (500 to 1 at the first point, 501 to 2 at the second), line for line; that line is not the one under the title; and with it taken out no line of the deck sets a seed} \
  [list [expr {[llength $SD_S0] > 5}] \
        [expr {[string map {{.options seed=500} {.options seed=1}} $SD_S0] eq $SD_N0}] \
        [expr {[string map {{.options seed=501} {.options seed=2}} $SD_S1] eq $SD_N1}] \
        [lsearch -exact $SD_S0 {.options seed=500}] [lsearch -exact $SD_N0 {.options seed=1}] \
        [expr {[lsearch -exact $SD_N0 {.options seed=1}] > 1}] \
        [llength [lsearch -all -regexp $SD_N0 {(?i)seed\s*=}]] \
        [expr {[llength [std_without $SD_N0 {^\.options seed=1$}]] == [llength $SD_N0] - 1}]] \
  [list 1 1 1 [lsearch -exact $SD_N0 {.options seed=1}] [lsearch -exact $SD_S0 {.options seed=500}] 1 1 1]
set SD_C0 [std_deck card [dict create enabled 1 seed 500 axes $ST_AX] 0]
set SD_CN [std_deck card [dict create enabled 1 axes $ST_AX] 0]
check {STD2 a sheet with a seed card of its own: at a point of a campaign with Seed 500 the campaign's seed line is the line under the title, the sheet's card is the next line and is as the user wrote it, and with those two lines taken out the deck is the deck of the sheet with no card with its seed line taken out; at a point of a campaign with no Seed the deck carries the sheet's card alone, where the user wrote it} \
  [list [lrange $SD_C0 0 2] \
        [expr {[lreplace $SD_C0 1 2] eq [std_without $SD_S0 {^\.options seed=500$}]}] \
        [lsearch -all -regexp $SD_C0 {(?i)seed\s*=}] [lsearch -all -regexp $SD_CN {(?i)seed\s*=}] [lindex $SD_CN 1]] \
  [list {{* seed} {.options seed=500} {.option seed=42}} 1 {1 2} 1 {.option seed=42}]

if {[sim_kind_bin] eq {}} {
  puts "skip: K1 K2 K3 K5 D1 D2 D3 D4 BG1 BG2 NS1 NS2 NS3 NS5 NS6 NS7 NS8 NS9 NS10 NS11 NS12 NS13 SC0 SC1 SC2 SC3 SC4 SC5 SC6 SC7 SC8 SC9 SC10 SC11 SC12 SC13 HR1 HR2 HR3 HR4 need ngspice on PATH"
  check {K4 the reason bands D and BG give for not running says what was measured: an unsound printer, a printer that could not be measured, or the path of the scratch directory} \
    [r_k4] {1 1 0 1 {}}
  check {NS4 the Campaign form's Seed label says what an empty field does: ASE-L seeds the points itself, from the default seed, unless the bench sets one} \
    [r_ans ase::ui::lbl_camp_seed_why] \
    {leave it empty and ASE-L seeds the points itself, from 1, unless the bench sets a seed}
  r_finish
}

# ============================================================================
# K. WHICH KIND OF SIMULATOR THIS IS
# ============================================================================
set KDIR [file join $scratch simkind]
set KSHOW [sim_kind_show $KDIR]
set KSEED [sim_kind_unseeded $KDIR]
puts "MEASURE K simulator=[sim_kind_banner] ([lindex [sim_kind_bin] 0])\
 show-printer=$KSHOW a-deck-with-no-seed=$KSEED"
check {K1 the kind of the installed simulator could be measured, by decks of the suite's own} \
  [list [expr {$KSHOW in {sound unsound}}] [expr {$KSEED in {repeats afresh}}]] {1 1}

catch {ase::sim_caps_clear}
catch {ase::sim_clear}
catch {ase::op_tier_force_set {}}
set KCAP {}
set kcaps [r_ans ase::sim_capabilities ngspice]
if {$kcaps eq {NOPROC} || [string match RAISED:* $kcaps]} {
  set KCAP $kcaps
} else {
  catch {set KCAP [dict get $kcaps altshow_op_dump]}
}
check {K2 the product's own probe reads this simulator's `show` printer the way the suite's deck does} \
  [list $KSHOW $KCAP] \
  [list $KSHOW [expr {$KSHOW eq {sound} ? 1 : $KSHOW eq {unsound} ? 0 : {THE-KIND-WAS-NOT-MEASURED}}]]

check {K4 the reason bands D and BG give for not running says what was measured: an unsound printer, a printer that could not be measured, or the path of the scratch directory} \
  [r_k4] {1 1 0 1 {}}

## K5 -- EVERY START OF THE SIMULATOR IS BOUNDED, the one that asks for its
## version too. A stand-in that never answers is put first on PATH for the one
## call; with the bound shortened the helper gives it up and answers no banner.
## Without a `timeout` command there is nothing to bound with.
if {[auto_execok timeout] eq {}} {
  puts "skip: K5 a simulator that never answers is given up: there is no timeout command here"
} else {
  check {K5 a simulator that never answers `--version` is given up at the bound: no banner, and the call came back long before the stand-in would have} \
    [apply {{dir} {
      file mkdir $dir
      set f [file join $dir ngspice]
      set fd [open $f w] ; puts $fd "#!/bin/sh\nexec sleep 20" ; close $fd
      file attributes $f -permissions 0755
      set path0 $::env(PATH) ; set memo0 [array get ::sim_kind_memo] ; set bound0 $::sim_kind_bound
      set ::env(PATH) "$dir:$path0" ; auto_reset
      array unset ::sim_kind_memo ; array set ::sim_kind_memo {}
      set ::sim_kind_bound 2
      set standin [expr {[lindex [sim_kind_bin] 0] eq $f}]
      set t0 [clock milliseconds]
      set b [sim_kind_banner]
      set ms [expr {[clock milliseconds] - $t0}]
      set ::env(PATH) $path0 ; auto_reset
      array unset ::sim_kind_memo ; array set ::sim_kind_memo $memo0
      set ::sim_kind_bound $bound0
      return [list $standin $b [expr {$ms < 12000}]]
    }} [file join $scratch k5]] {1 {} 1}
}

# --- the one-transistor deck -------------------------------------------------
# The deck of section R of test_ase_optier_0963, with ONE change that row D4
# needs: the gate source is a pulse that starts at 1.8 V and sits at 1.0 V from
# 2 ns to 12 ns, so the operating point (1.8 V) and the end of a 5 ns transient
# (1.0 V) are two different states of the transistor.
set RDEV {@m.xi1.m1}
set RPAR {{id 0} {gm 1} {gds 1} {vgs 2} {vds 2}}
set RCORE ".model zmod nmos level=1 vto=0.7 kp=100u\n.subckt zinner d g s b\nM1 d g s\
 b zmod w=10u l=1u\n.ends\nXI1 zd zg 0 0 zinner\nV1 zd 0 1.8\nV2 zg 0 pulse(1.8 1.0\
 1n 1n 1n 10n 20n)\n"
set RNL "** sch_path: /zz.sch\n**.subckt zzcell\n$RCORE**.ends\n.end\n"
set RBLK ".save all"
foreach p $RPAR { append RBLK "\n.save ${RDEV}\[[lindex $p 0]\]" }
append RBLK "\n"
set AN_OP   {{type op enabled 1} {type dc enabled 0} {type ac enabled 0} {type tran enabled 0}}
set AN_BOTH {{type op enabled 1} {type dc enabled 0} {type ac enabled 0} {type tran enabled 1 step 1n stop 5n}}

proc r_state {an tag} {
  global scratch
  set st [ase::state_default]
  dict set st design [dict create lib zzlib cell zzcell view schematic]
  dict set st rundir [file join $scratch $tag]
  dict set st analyses $an
  dict set st save_op_params {}
  dict set st outputs {}
  return $st
}
## tier and reason of what the product would do, as one list.
proc r_tier {st} {
  set d [r_ans ase::op_save_tier $st]
  if {$d eq {NOPROC} || [string match RAISED:* $d]} { return $d }
  set out {}
  foreach k {tier reason} {
    if {[catch {dict get $d $k} v]} { set v "NOKEY-$k" }
    lappend out $v
  }
  return $out
}
## One whole run through the product: the netlist into the run directory, the
## deck rendered and run, the answer waited for.
proc r_run {st} {
  global RNL RBLK
  ase::op_cards_put $RNL $RBLK
  set rd [ase::rundir $st]
  file delete -force $rd
  file mkdir $rd
  set nlf [file join $rd zzcell.spice]
  set fd [open $nlf w] ; puts -nonewline $fd $RNL ; close $fd
  set tier [r_tier $st]
  if {[catch {ase::run_deck $st $nlf} id]} {
    return [dict create rc "RUNRAISED:$id" tier $tier raw {} deck {}]
  }
  if {[catch {ase::wait $id} rc]} { set rc "WAITRAISED:$rc" }
  set raw {}
  catch {set raw [[ase::backend_hook ngspice raw_file] $st]}
  return [dict create rc $rc tier $tier raw $raw deck [r_slurp [file join $rd zzcell_ase.spice]]]
}
## The five numbers as the schematic annotation gets them: the results file is
## annotated the way the product annotates it, and each number is read through
## every spelling the product's reader tries, the first that is a number.
proc r_read {raw} {
  global RDEV RPAR
  catch {xschem raw clear}
  if {$raw eq {} || ![file isfile $raw]} { return NO-RESULTS-FILE }
  if {[catch {xschem annotate_op $raw 0 op} e]} { return "ANNOTATE-RAISED:$e" }
  set out {}
  foreach p $RPAR {
    lassign $p par kind
    set val {}
    set alts [r_ans op_annot::_wrap_alts $RDEV $par $kind]
    if {$alts eq {NOPROC} || [string match RAISED:* $alts]} { return $alts }
    foreach v $alts {
      set x [r_ans op_annot::raw_or_blank $v]
      if {[r_ans op_annot::_finite $x] eq {1}} { set val $x ; break }
    }
    lappend out $val
  }
  return $out
}
proc r_nnum {vals} {
  if {![string is list $vals]} { return $vals }
  set n 0
  foreach v $vals { if {[string is double -strict $v]} { incr n } }
  return $n
}
## 1 when two lists of numbers agree to the figures `show` prints. The comment
## above op_annot::opdump_path gives the bound of that printer; the door here is
## wider than it and far narrower than any two numbers of the deck are apart.
proc r_agree {a b} {
  if {![string is list $a] || ![string is list $b]} { return 0 }
  if {[llength $a] != [llength $b] || ![llength $a]} { return 0 }
  foreach x $a y $b {
    if {![string is double -strict $x] || ![string is double -strict $y]} { return 0 }
    set m [expr {abs($x) > abs($y) ? abs($x) : abs($y)}]
    if {abs($x - $y) > 2e-5 * $m + 1e-30} { return 0 }
  }
  return 1
}

set K3ST [r_state $AN_OP k3run]
ase::op_cards_put $RNL $RBLK
check {K3 left to itself the product asks with one dump on a sound printer and with one request per number on an unsound one, and with the short write line on neither} \
  [list $KSHOW [r_tier $K3ST]] \
  [list $KSHOW [expr {$KSHOW eq {sound} ? {d dump} :
                      $KSHOW eq {unsound} ? {c dumpunsound} : {THE-KIND-WAS-NOT-MEASURED}}]]

# ============================================================================
# D. THE DUMP SHAPE, ON A REAL RUN
# ============================================================================
set D_WHY [r_dump_why $KSHOW $scratch]
if {$D_WHY ne {}} {
  puts "skip: D1 D2 D3 D4 BG1 BG2 the dump shape on a real run: $D_WHY"
} else {

set DST [r_state $AN_OP drun]
set DR [r_run $DST]
set DRAW [dict get $DR raw]
set DDECK [dict get $DR deck]
set d_cards [regexp -all -line {^\.save\s+@} $DDECK]
set d_alt [regexp -all -line {^\s*set altshow\s*$} $DDECK]
set d_show [regexp -all -inline -line {^\s*show all > (\S+)\s*$} $DDECK]
set d_target [lindex $d_show 1]
check {D1 left to itself a run on this simulator asks for the device numbers with one dump: no request per number in the deck, the dump asked for once, and the simulator wrote it where the deck said, beside the results file} \
  [list [dict get $DR tier] [dict get $DR rc] $d_cards $d_alt [expr {[llength $d_show] / 2}] \
        [expr {$DRAW ne {} && [file isfile $DRAW]}] \
        [expr {$d_target ne {} && [file isfile $d_target] && [file size $d_target] > 0}] \
        [expr {$d_target ne {} && [file dirname $d_target] eq [file dirname $DRAW]}]] \
  {{d dump} 0 0 1 1 1 1 1}

set VD [r_read $DRAW]
ase::op_tier_force_set c
set CST [r_state $AN_OP crun]
set CR [r_run $CST]
ase::op_tier_force_set {}
set VC [r_read [dict get $CR raw]]
puts "MEASURE D by itself ([dict get $DR tier]): $VD ; per-device ([dict get $CR tier]): $VC"
check {D2 the five numbers of the transistor reach the annotation through the dump, each a number, and they are the numbers the per-device shape gives for the same deck} \
  [list [r_nnum $VD] [r_nnum $VC] [dict get $CR tier] [r_agree $VD $VC] \
        [expr {[string is double -strict [lindex $VD 0]] && [lindex $VD 0] > 1e-6}]] \
  {5 5 {c forced} 1 1}

## D3 -- THE PATH WAS TAKEN. The numbers above could have come out of the
## results file. With the dump put aside the same results file gives none of
## them, and with it back, annotated again as a user does who presses the key
## twice, the same five.
set d3 NO-DUMP
if {$d_target ne {} && [file isfile $d_target]} {
  set aside "$d_target.aside"
  file rename -force $d_target $aside
  set v_aside [r_read $DRAW]
  file rename -force $aside $d_target
  set v_back [r_read $DRAW]
  set d3 [list [r_nnum $v_aside] [r_nnum $v_back] [expr {$v_back eq $VD}]]
}
check {D3 the numbers are read from the dump and not from the results file: with the dump put aside the same results file annotates none of the five, and with it back a second annotation gives the same five again} \
  $d3 {0 5 1}

## D4 -- THE OPERATING POINT, NOT THE END OF THE TRANSIENT. `show` prints the
## state the circuit is in when it is asked. The control is a deck of the
## suite's own that asks AFTER the transient: there the gate is at its low
## level. The product's deck, with the same transient enabled, must give the
## operating point's numbers.
set late NOVALUE
catch {
  sim_kind_run $KDIR simkind_late.sp "* dump taken after the transient\n$RCORE.control\nop\ntran\
 1n 5n\nset altshow\nshow all > simkind_late.txt\n.endc\n.end\n"
  set inblk 0
  foreach l [split [r_slurp [file join $KDIR simkind_late.txt]] "\n"] {
    if {[regexp {^([^ ][^:]*):$} $l -> dv]} { set inblk [expr {$dv eq {m.xi1.m1}}] ; continue }
    if {$inblk && [regexp {^\s+vgs\s+=\s+(\S+)} $l -> lv]} { set late $lv ; break }
  }
}
set TST [r_state $AN_BOTH trun]
set TR [r_run $TST]
set VT [r_read [dict get $TR raw]]
puts "MEASURE D4 with a transient ([dict get $TR tier]): $VT ; vgs in a dump taken after the transient: $late"
check {D4 with a transient after the operating point the dump still holds the operating point: the same five numbers as the run without the transient, where a dump taken after the transient reads another gate voltage} \
  [list [dict get $TR tier] [dict get $TR rc] [r_nnum $VT] [r_agree $VT $VD] \
        [expr {[string is double -strict $late] && [string is double -strict [lindex $VD 3]]
               && abs($late - [lindex $VD 3]) > 0.1}]] \
  {{d dump} 0 5 1 1}
catch {xschem raw clear}

# ============================================================================
# BG. THE SAME, ON THE SHIPPED BANDGAP BENCH
# ============================================================================
# The setup of section X of test_ase_optier_0963: the bench as the product
# opens it, its own committed settings, the transient shortened and nothing
# else. That section forces the shape of every run it makes; this band is the
# run the user makes, with nothing forced.
set X_ROOT  [file join $repo sky130A xschem_libs sky130_tests_ase tb_bandgap]
set X_STATE [file join $X_ROOT ngspice_state1 tb_bandgap.state]
set X_SCH   [file join $X_ROOT schematic tb_bandgap.sch]
set X_TRAN  {{type op enabled 1} {type dc enabled 0} {type ac enabled 0} {type tran enabled 1 stop 2u step 1u}}
if {![file isfile $X_SCH] || ![file isfile $X_STATE]} {
  puts "skip: BG1 BG2 the shipped bandgap bench is not in this tree"
} else {
  set ::SKYWATER_MODELS [file join $repo sky130A models libs.tech combined]
  set X_DEFS [file join $scratch xlibrary.defs]
  set fx [open $X_DEFS w]
  foreach xl {sky130_tests_ase sky130_tests sky130_fd_pr} {
    puts $fx "DEFINE $xl [file join $repo sky130A xschem_libs $xl]"
  }
  puts $fx "DEFINE devices [file join $repo xschem_libs_newsym devices]"
  close $fx
  set ::XSCHEM_LIBRARY_DEFS $X_DEFS
  set ::library_registry_defs_only 1
  catch {uplevel #0 [list source [file join $repo sky130A sky130_procs.tcl]]}
  catch {xschem raw clear}
  xschem load $X_SCH
  set X_KEY {}
  catch {
    set X_KEY [ase::session_key {*}[ase::design_of_path [file normalize $X_SCH]]]
    ase::session_open $X_KEY $X_STATE
  }
  ## One run of the bench. Answers the shape taken, the exit code, the names
  ## asked for and what the annotation reads for each (a number, or {}).
  proc bg_run {force tag} {
    global X_KEY X_TRAN scratch
    if {$X_KEY eq {}} { return NOSESSION }
    set st [ase::session_state $X_KEY]
    dict set st rundir [file join $scratch $tag]
    file delete -force [dict get $st rundir]
    file mkdir [dict get $st rundir]
    dict set st save_op_params 1
    dict set st analyses $X_TRAN
    ase::session_update $X_KEY $st
    ase::op_tier_force_set $force
    set out NORUN
    if {[catch {
      set nl [ase::netlist [ase::session_state $X_KEY]]
      set blk [ase::op_cards_block]
      set names [ase::op_cards_names $blk]
      set tier [r_tier [ase::session_state $X_KEY]]
      set t0 [clock milliseconds]
      set rc [ase::wait [ase::run_deck [ase::session_state $X_KEY] $nl]]
      set ms [expr {[clock milliseconds] - $t0}]
      set raw [[ase::backend_hook ngspice raw_file] [ase::session_state $X_KEY]]
      catch {xschem raw clear}
      catch {xschem annotate_op $raw 0 op}
      set vals [dict create]
      foreach n $names {
        set val {}
        foreach sp [list $n "i($n)" "v($n)"] {
          set x [op_annot::raw_or_blank $sp]
          if {[op_annot::_finite $x] eq {1}} { set val $x ; break }
        }
        dict set vals $n $val
      }
      catch {xschem raw clear}
      set out [dict create tier $tier rc $rc wall $ms names $names vals $vals \
                 devices [llength [ase::op_cards_devices $blk]] \
                 dump [file isfile [string tolower [file rootname $raw]].opinfo]]
    } err]} { set out "RAISED:$err" }
    ase::op_tier_force_set {}
    return $out
  }
  set BD [bg_run {} bgd]
  set BC [bg_run c bgc]
  set bg1 $BD ; set bg2 [list $BD $BC]
  if {[string is list $BD] && ![catch {dict get $BD vals} bdv] &&
      [string is list $BC] && ![catch {dict get $BC vals} bcv]} {
    set blank {}
    dict for {n v} $bdv { if {$v eq {}} { lappend blank $n } }
    set nreq [llength [dict get $BD names]]
    ## counts, and the first few names: a failing row must not print every name
    set bg1 [list [dict get $BD tier] [dict get $BD rc] [expr {$nreq > 0}] \
                  [expr {[dict size $bdv] == $nreq}] [llength $blank] [lrange $blank 0 2] \
                  [dict get $BD dump]]
    set onlyc {} ; set onlyd {} ; set off {} ; set both 0 ; set worst 0
    dict for {n vc} $bcv {
      set vd {}
      catch {set vd [dict get $bdv $n]}
      if {$vc ne {} && $vd eq {}} { lappend onlyc $n }
      if {$vc eq {} && $vd ne {}} { lappend onlyd $n }
      if {$vc ne {} && $vd ne {}} {
        incr both
        set m [expr {abs($vc) > abs($vd) ? abs($vc) : abs($vd)}]
        set rel [expr {$m > 0 ? abs($vc - $vd) / $m : 0.0}]
        if {$rel > $worst} { set worst $rel }
        if {$rel > 2e-5} { lappend off [list $n $vc $vd] }
      }
    }
    puts "MEASURE BG by itself: [dict get $BD tier] rc=[dict get $BD rc] wall=[dict get $BD wall]ms\
 asked=$nreq devices=[dict get $BD devices] blank=[llength $blank] ; per-device:\
 [dict get $BC tier] rc=[dict get $BC rc] wall=[dict get $BC wall]ms ; read in both: $both ;\
 worst relative difference [format %.3e $worst]"
    set bg2 [list [dict get $BC tier] [dict get $BC rc] \
                  [expr {$both == $nreq && [llength [dict get $BC names]] == $nreq}] \
                  [llength $onlyc] [llength $onlyd] [llength $off] \
                  [concat [lrange $onlyc 0 2] [lrange $onlyd 0 2] [lrange $off 0 2]]]
  }
  check {BG1 the shipped bandgap bench, run with nothing forced on this simulator, asks with one dump, and every device number it asks for is read back: none is blank} \
    $bg1 {{d dump} 0 1 1 0 {} 1}
  check {BG2 and each is the number the per-device shape gives on the same bench, to the figures the dump prints: none read by one shape only, none apart} \
    $bg2 {{c forced} 0 1 0 0 0 {}}
}

}
catch {ase::op_tier_force_set {}}
catch {xschem raw clear}

# ============================================================================
# NS. WHAT A CAMPAIGN WITH NO SEED IS TOLD, AGAINST CAMPAIGNS THAT ARE RUN
# ============================================================================
# The deck's resistor is drawn by the simulator's own `agauss`, and the two
# points of each campaign ask for the same temperature, so two points differ
# by nothing but what the simulator draws for itself.
set NS_NL "* seed\n.param rv=agauss(1000,100,1)\nv1 in 0 dc 1\nr1 in out {rv}\nr2 out 0 1k\n.end\n"
## ITEM L OF THE SECOND ROUND: a campaign with no seed of its own, on a bench
## that sets none, is seeded by ASE-L. The sentence it was told until then (what
## each kind of simulator draws with no seed in the deck) is NS_SAID_NONE, which
## stays for a bench whose options hold a seed row the simulator skips.
set NS_SAID {campaign: this campaign has no seed of its own, so ASE-L seeds its points from 1; shard N is seeded 1+N, so each point has its own draw, the same on every run, and a single point can be re-run on its own and give the same answer; type a Seed to choose another}
set NS_SAID_NONE {campaign: this campaign has no seed, so nothing here seeds what the simulator draws for itself: a simulator that seeds itself anew at every start draws differently at every point and on every run, and one that starts from a fixed seed draws the same values at every point; set a seed and each point gets its own draw, the same on every run}
proc ns_camp {tag sweep {opts {}}} {
  global scratch NS_NL
  set dir [file join $scratch $tag]
  file delete -force $dir
  file mkdir $dir
  set st [ase::state_default]
  dict set st design [dict create cell rc lib $dir]
  dict set st rundir $dir
  dict set st simulator ngspice
  dict set st save_all_v 1
  dict set st options $opts
  dict set st analyses {{type tran enabled 1 step 1u stop 10u}}
  dict set st outputs {{expr v(out) plot 1 save 1}}
  dict set st measurements {{name vmax analysis tran kind max target v(out)}}
  dict set st sweep $sweep
  set said [r_ans ase::campaign_notes ngspice $st]
  set r [r_ans ase::campaign_run ngspice $st $NS_NL]
  set status $r
  catch {set status [dict get $r status]}
  set exits {} ; set vals {}
  catch {
    foreach row [lrange [ase::campaign_index_read $st] 1 end] {
      lappend exits [lindex $row 2] ; lappend vals [lindex $row 4]
    }
  }
  set seeds {}
  catch {
    foreach sd [lsort [glob -nocomplain -type d [file join [ase::campaign_dir $st] shard-*]]] {
      lappend seeds [regexp -all -inline -nocase {seed=[-0-9a-z]+} [r_slurp [file join $sd rc_ase.spice]]]
    }
  }
  return [dict create status $status exits $exits vals $vals seeds $seeds said $said]
}
set NS_AXES {{kind temp values {27 27}}}
set NU1 [ns_camp nsu1 [dict create enabled 1 axes $NS_AXES]]
set NU2 [ns_camp nsu2 [dict create enabled 1 axes $NS_AXES]]
set NSD1 [ns_camp nss1 [dict create enabled 1 seed 500 axes $NS_AXES]]
set NSD2 [ns_camp nss2 [dict create enabled 1 seed 500 axes $NS_AXES]]
puts "MEASURE NS simulator=[sim_kind_banner] a-deck-with-no-seed=$KSEED ; no seed: run 1\
 [dict get $NU1 vals] run 2 [dict get $NU2 vals] ; seed 500: run 1 [dict get $NSD1 vals]\
 run 2 [dict get $NSD2 vals]"

check {NS1 a campaign with no seed of its own is told, before it runs, that ASE-L seeds its points and which seed each carries: the sentence written here, word for word, and no promise that the draws differ the next time} \
  [list [lindex [dict get $NU1 said] 1] \
        [regexp -all {will differ the next time} [join [dict get $NU1 said] "\n"]]] \
  [list $NS_SAID 0]

## What such a campaign then draws, on either kind of simulator: its own value
## at each point, the same again when the campaign is run again, the decks
## carrying the default seed and the default seed plus one. Until item L this
## row held the other answer for each kind: one value four times where a deck
## with no seed repeats, four values where it draws afresh, and no seed in a
## deck. And a seed row the simulator skips is left as the bench wrote it: no
## seed of ASE-L's beside it, and the sentence of a deck nothing seeds.
set u1 [dict get $NU1 vals] ; set u2 [dict get $NU2 vals]
set NZ1 [ns_camp nsz1 [dict create enabled 1 axes $NS_AXES] {{name seed value 0}}]
set NZ2 [ns_camp nsz2 [dict create enabled 1 axes $NS_AXES] {{name seed value 0}}]
set z1 [dict get $NZ1 vals] ; set z2 [dict get $NZ2 vals]
puts "MEASURE NS2 simulator=[sim_kind_banner] a-deck-with-no-seed=$KSEED ; no Seed and options seed 0:\
 run 1 $z1 run 2 $z2"
check {NS2 a campaign with no seed of its own, run twice on this simulator, draws as the sentence says: another value at each of its two points, the same two values in the second run, on either kind of simulator, and its decks carry seed=1 and seed=2; with a seed row the simulator skips in the bench's options (seed 0) ASE-L adds none, the campaign is told what each kind of simulator draws with no seed, and this one does that} \
  [list [dict get $NU1 status] [dict get $NU2 status] [dict get $NU1 exits] [dict get $NU2 exits] \
        [expr {[llength $u1] == 2 && [string is double -strict [lindex $u1 0]]
               && [string is double -strict [lindex $u1 1]]}] \
        [expr {[lindex $u1 0] ne [lindex $u1 1]}] [expr {$u1 eq $u2}] \
        [dict get $NU1 seeds] \
        [list $KSEED [lindex [dict get $NZ1 said] 1] [dict get $NZ1 seeds] [dict get $NZ1 exits] \
              [expr {[llength $z1] == 2 && [string is double -strict [lindex $z1 0]]}] \
              [expr {[lindex $z1 0] eq [lindex $z1 1]}] [expr {$z1 eq $z2}]]] \
  [list done done {0 0} {0 0} 1 1 1 {seed=1 seed=2} \
        [list $KSEED $NS_SAID_NONE {seed=0 seed=0} {0 0} 1 \
              [expr {$KSEED eq {repeats} ? 1 : 0}] [expr {$KSEED eq {repeats} ? 1 : 0}]]]

set s1 [dict get $NSD1 vals] ; set s2 [dict get $NSD2 vals]
check {NS3 the cure the sentence names holds on this simulator: with a seed the two points draw differently, a second run of the campaign repeats both, and the decks carry the seed and the seed plus one} \
  [list [dict get $NSD1 status] [dict get $NSD2 status] [dict get $NSD1 exits] \
        [expr {[llength $s1] == 2 && [string is double -strict [lindex $s1 0]]
               && [string is double -strict [lindex $s1 1]]}] \
        [expr {[lindex $s1 0] ne [lindex $s1 1]}] [expr {$s1 eq $s2}] \
        [dict get $NSD1 seeds]] \
  {done done {0 0} 1 1 1 {seed=500 seed=501}}

check {NS4 the Campaign form's Seed label says what an empty field does: ASE-L seeds the points itself, from the default seed, unless the bench sets one} \
  [r_ans ase::ui::lbl_camp_seed_why] \
  {leave it empty and ASE-L seeds the points itself, from 1, unless the bench sets a seed}

## NS5 -- THE SAME FAMILY, ONE FORM OVER: the sentence the Tran form prints
## under its noise table for the kinds a seed repeats (RTS noise, random
## sources), on a bench with no seed. It read "... repeat only when a seed is
## set", which is untrue of a simulator that starts from a fixed seed: there
## they repeat with none. The deck is the suite's own, one random source and
## one RTS source, read by the average of each over the transient.
proc ns_noise {seedline} {
  global KDIR
  set out [sim_kind_run $KDIR simkind_noise.sp "* a random source and an RTS source\nv1 a 0 dc 0\
 trrandom(2 1u 0 1 0)\nr1 a 0 1k\nv2 b 0 dc 0 trnoise(0 1u 0 0 5m 18u 30u)\nr2 b 0\
 1k\n$seedline\n.control\ntran 1u 2m\nmeas tran ava avg v(a) from=0 to=2m\nmeas tran avb avg\
 v(b) from=0 to=2m\n.endc\n.end\n"]
  set r {}
  foreach k {ava avb} {
    if {[regexp -line "^$k\\s+=\\s+(\\S+)" $out -> v]} { lappend r $v } else { lappend r NOVALUE }
  }
  return $r
}
set n0a [ns_noise {}] ; set n0b [ns_noise {}]
set n7a [ns_noise {.options seed=7}] ; set n7b [ns_noise {.options seed=7}]
puts "MEASURE NS5 simulator=[sim_kind_banner] random source and RTS source, averages: no seed $n0a\
 then $n0b ; seed 7 $n7a then $n7b"
check {NS5 a random source and an RTS source repeat exactly under a seed on this simulator, and with none in the deck do what the Tran form's sentence says its kind does: the same on every run where a deck with no seed repeats, afresh where it does not} \
  [list $KSEED [expr {[lsearch -exact [concat $n0a $n0b $n7a $n7b] NOVALUE] < 0}] \
        [expr {$n7a eq $n7b}] [expr {$n0a eq $n0b}] \
        [r_ans ::ase::backend::ngspice::noise_seed_sentences {} {random rts} 0]] \
  [list $KSEED 1 1 [expr {$KSEED eq {repeats} ? 1 : 0}] \
        [list {Random sources and RTS noise repeat exactly under a seed (the Seed field of Simulation > Campaign…, or seed in Simulation > Options…); with none in the deck ngspice 45.2 draws them afresh on every run and a build that seeds its start-up stream from rndseed draws the same on every run.}]]

# ============================================================================
# NS6 to NS8. THE SEED ROW OF THE BENCH'S OWN OPTIONS, UNDER A CAMPAIGN
# ============================================================================
# Every point's deck carries the bench's options, so with a seed row there a
# campaign with no seed of its own is not a campaign of decks with no seed.
# The note said what such decks do, which is untrue on either kind of
# simulator: a number gives every point the same draws, `random` fresh ones.
# The expectations are the same on both kinds, and each campaign is run twice.
proc ns_four {a b} {
  set va [dict get $a vals] ; set vb [dict get $b vals]
  set num 1
  foreach v [concat $va $vb] { if {![string is double -strict $v]} { set num 0 } }
  return [list [dict get $a status] [dict get $b status] [dict get $a exits] [dict get $b exits] \
               [expr {[llength $va] == 2 && [llength $vb] == 2 && $num}] \
               [llength [lsort -unique [concat $va $vb]]] [expr {$va eq $vb}] [dict get $a seeds]]
}
set NS_NOSEED [dict create enabled 1 axes $NS_AXES]
set NO1 [ns_camp nso1 $NS_NOSEED {{name seed value 5}}]
set NO2 [ns_camp nso2 $NS_NOSEED {{name seed value 5}}]
set NR1 [ns_camp nsr1 $NS_NOSEED {{name seed value random}}]
set NR2 [ns_camp nsr2 $NS_NOSEED {{name seed value random}}]
set NC1 [ns_camp nsc1 [dict create enabled 1 seed 500 axes $NS_AXES] {{name seed value random}}]
set NC2 [ns_camp nsc2 [dict create enabled 1 seed 500 axes $NS_AXES] {{name seed value random}}]
puts "MEASURE NS6-8 simulator=[sim_kind_banner] options seed 5: run 1 [dict get $NO1 vals] run 2\
 [dict get $NO2 vals] ; options seed random: run 1 [dict get $NR1 vals] run 2 [dict get $NR2 vals] ;\
 campaign seed 500 over options seed random: run 1 [dict get $NC1 vals] run 2 [dict get $NC2 vals]"
check {NS6 a campaign with no seed on a bench whose options set seed 5 is told that every point's deck carries that seed and draws the same, and it does: one value at both points and in both runs, seed=5 in both decks} \
  [list [lindex [dict get $NO1 said] 1] [ns_four $NO1 $NO2]] \
  [list {campaign: this campaign has no seed of its own and the bench's options set seed to 5, which every point's deck carries: what follows the seed is drawn the same at every point and on every run; give the campaign a seed and each point gets its own draw, the same on every run} \
        {done done {0 0} {0 0} 1 1 1 {seed=5 seed=5}}]
check {NS7 with seed random in the bench's options it is told that every point draws afresh, and it does: four values in two points and two runs, seed=random in both decks} \
  [list [lindex [dict get $NR1 said] 1] [ns_four $NR1 $NR2]] \
  [list {campaign: this campaign has no seed of its own and the bench's options set seed to random, which every point's deck carries: what follows the seed is drawn afresh at every point and on every run; give the campaign a seed and each point gets its own draw, the same on every run} \
        {done done {0 0} {0 0} 1 4 0 {seed=random seed=random}}]
check {NS8 the cure both sentences name holds over such a row: the campaign's own seed takes the row's place in every deck, the two points draw differently and a second run repeats both} \
  [list [lindex [dict get $NC1 said] 1] [ns_four $NC1 $NC2]] \
  [list {campaign: seeded from 500; shard N is seeded 500+N, so a single point can be re-run on its own and give the same answer} \
        {done done {0 0} {0 0} 1 2 1 {seed=500 seed=501}}]

# ============================================================================
# NS9, NS10. THE TRAN FORM'S SENTENCE, AGAINST ORDINARY RUNS
# ============================================================================
# One RTS source, run through the product's own run path (the deck rendered by
# ASE-L and started by it), read by the average of the source over the
# transient. The sentence is the one the form prints for the same state and
# the same netlist (ase::stimuli_seed_report).
set NO_NL "* one rts source\nvrts rts 0 dc 0\nrrts rts 0 1k\n.end\n"
set NO_ROW {type tran enabled 1 step 1u stop 2m noise {{src vrts func trnoise rtsam 5m rtscapt 18u rtsemt 30u}}}
proc ns_ordinary {tag opts {sweep {}}} {
  global scratch NO_NL NO_ROW
  set st [ase::state_default]
  if {$sweep ne {}} { dict set st sweep $sweep }
  dict set st design [dict create lib zzlib cell rtsb view schematic]
  dict set st rundir [file join $scratch $tag]
  dict set st simulator ngspice
  dict set st options $opts
  dict set st analyses [list $NO_ROW]
  dict set st outputs {{expr v(rts) plot 1 save 1}}
  dict set st measurements {{name avrts analysis tran kind avg target v(rts)}}
  set rd [ase::rundir $st]
  file delete -force $rd
  file mkdir $rd
  set nlf [file join $rd rtsb.spice]
  set fd [open $nlf w] ; puts -nonewline $fd $NO_NL ; close $fd
  set rep [r_ans ase::stimuli_seed_report ngspice $st $NO_ROW $NO_NL]
  set said NOREPORT ; set how NOREPORT
  catch {set said [dict get $rep sentences] ; set how [dict get $rep how]}
  set rc NORUN
  if {[catch {set rc [ase::wait [ase::run_deck $st $nlf]]} e]} { set rc "RAISED:$e" }
  set lines [regexp -all -inline -nocase -line {^\.options\s+seed=\S+\s*$} [r_slurp [file join $rd rtsb_ase.spice]]]
  set val NOVALUE
  foreach f [lsort [glob -nocomplain -type f [file join $rd *]]] {
    if {[string match *.raw $f] || [file size $f] > 400000} { continue }
    if {[regexp -line {^\s*avrts\s*=\s*(\S+)} [r_slurp $f] -> v]} { set val $v ; break }
  }
  return [dict create rc $rc lines $lines val $val said $said how $how]
}
set OD1 [ns_ordinary nod1 {}]
set OD2 [ns_ordinary nod2 {}]
set OS2 [ns_ordinary nos2 {{name seed value 2}}]
set OR1 [ns_ordinary nor1 {{name seed value random}}]
set OR2 [ns_ordinary nor2 {{name seed value random}}]
set OR3 [ns_ordinary nor3 {{name seed value random}}]
puts "MEASURE NS9-10 simulator=[sim_kind_banner] RTS average of an ordinary run: no seed set\
 [dict get $OD1 val] then [dict get $OD2 val] ; options seed 2 [dict get $OS2 val] ; options seed\
 random [dict get $OR1 val], [dict get $OR2 val], [dict get $OR3 val]"
check {NS9 an ordinary run of a bench that sets no seed carries the seed ASE-L adds, the Tran form says so and where to set another, and the run repeats: the same RTS average twice, another under seed 2 in the options} \
  [list [dict get $OD1 how] [dict get $OD1 said] [dict get $OD1 rc] [dict get $OD2 rc] \
        [dict get $OD1 lines] [string is double -strict [dict get $OD1 val]] \
        [expr {[dict get $OD1 val] eq [dict get $OD2 val]}] \
        [dict get $OS2 how] [dict get $OS2 lines] \
        [expr {[string is double -strict [dict get $OS2 val]] && [dict get $OS2 val] ne [dict get $OD1 val]}]] \
  [list default [list {RTS noise repeats exactly under the seed ASE-L adds to the deck (seed=1) because the bench sets none; set seed in Simulation > Options… to choose another.}] 0 0 \
        {{.options seed=1}} 1 1 options {{.options seed=2}} 1]
check {NS10 with seed random in the bench's options the Tran form says RTS noise is drawn afresh on every run and where to set a number, and three runs give three averages; the deck carries that row and no seed of ASE-L's} \
  [list [dict get $OR1 how] [dict get $OR1 said] [dict get $OR1 rc] [dict get $OR2 rc] [dict get $OR3 rc] \
        [dict get $OR1 lines] \
        [expr {[string is double -strict [dict get $OR1 val]] && [string is double -strict [dict get $OR2 val]]
               && [string is double -strict [dict get $OR3 val]]}] \
        [llength [lsort -unique [list [dict get $OR1 val] [dict get $OR2 val] [dict get $OR3 val]]]]] \
  [list fresh [list {RTS noise is drawn afresh on every run, because the bench's options set seed to random; give seed a number there (Simulation > Options…) and it repeats exactly.}] 0 0 0 \
        {{.options seed=random}} 1 3]

# ============================================================================
# NS11 to NS13. THE REPAIRS AFTER THE REVIEW PASS: THE DECK OF AN ORDINARY RUN
# IS THE JUDGE, WITH A CAMPAIGN SWITCHED ON AND FOR EVERY SPELLING OF A SEED
# ============================================================================
# The Tran form's Run starts an ordinary run, whose deck carries the bench's
# own options and never the campaign's seed. With a campaign switched on the
# form answered for the campaign's points: "repeats exactly under the seed"
# over a deck that carried seed=random, and the sentence of a deck with no
# seed over one that carried ASE-L's.
set NS_CAMP7 [dict create enabled 1 seed 500 axes {{kind temp values {27 85}}}]
set NS_CAMP0 [dict create enabled 1 axes {{kind temp values {27 85}}}]
set CR1 [ns_ordinary ncr1 {{name seed value random}} $NS_CAMP7]
set CR2 [ns_ordinary ncr2 {{name seed value random}} $NS_CAMP7]
set CR3 [ns_ordinary ncr3 {{name seed value random}} $NS_CAMP7]
set CN1 [ns_ordinary ncn1 {} $NS_CAMP0]
set CN2 [ns_ordinary ncn2 {} $NS_CAMP0]
set CS1 [ns_ordinary ncs1 {} $NS_CAMP7]
puts "MEASURE NS11-12 simulator=[sim_kind_banner] RTS average of an ordinary run of a bench with a\
 campaign switched on: Seed 500 over options seed random [dict get $CR1 val], [dict get $CR2 val],\
 [dict get $CR3 val] ; no Seed and no row [dict get $CN1 val] then [dict get $CN2 val] ; Seed 500 and\
 no row [dict get $CS1 val]"
set NS_PTS_SEED {This is about an ordinary run of the bench. The points of its campaign carry the campaign's own seed instead (Seed 500 in Simulation > Campaign…, counted on from point to point), and repeat exactly under it.}
set NS_PTS_NONE {This is about an ordinary run of the bench. Its campaign has no Seed of its own (Simulation > Campaign…), so its points carry the seed ASE-L adds, counted on from point to point (seed=1 at the first), and repeat exactly under it.}
check {NS11 a campaign switched on with Seed 500 over seed random in the bench's options: an ordinary run of that bench carries the row and not the campaign's seed, the Tran form says RTS noise is drawn afresh on every run and that the campaign's points carry Seed 500 instead, and three runs give three averages} \
  [list [dict get $CR1 how] [dict get $CR1 said] [dict get $CR1 rc] [dict get $CR2 rc] [dict get $CR3 rc] \
        [dict get $CR1 lines] \
        [expr {[string is double -strict [dict get $CR1 val]] && [string is double -strict [dict get $CR2 val]]
               && [string is double -strict [dict get $CR3 val]]}] \
        [llength [lsort -unique [list [dict get $CR1 val] [dict get $CR2 val] [dict get $CR3 val]]]]] \
  [list fresh [list {RTS noise is drawn afresh on every run, because the bench's options set seed to random; give seed a number there (Simulation > Options…) and it repeats exactly.} $NS_PTS_SEED] 0 0 0 \
        {{.options seed=random}} 1 3]
check {NS12 a campaign switched on and no seed row: an ordinary run carries the seed ASE-L adds, with or without a Seed in the campaign, the Tran form says so and what the campaign's points carry, and the run repeats: one RTS average in three runs, the average of the same bench with no campaign} \
  [list [dict get $CN1 how] [dict get $CN1 said] [dict get $CS1 how] [dict get $CS1 said] \
        [dict get $CN1 rc] [dict get $CN2 rc] [dict get $CS1 rc] [dict get $CN1 lines] [dict get $CS1 lines] \
        [string is double -strict [dict get $CN1 val]] \
        [llength [lsort -unique [list [dict get $CN1 val] [dict get $CN2 val] [dict get $CS1 val] [dict get $OD1 val]]]]] \
  [list default [list {RTS noise repeats exactly under the seed ASE-L adds to the deck (seed=1) because the bench sets none; set seed in Simulation > Options… to choose another.} $NS_PTS_NONE] \
        default [list {RTS noise repeats exactly under the seed ASE-L adds to the deck (seed=1) because the bench sets none; set seed in Simulation > Options… to choose another.} $NS_PTS_SEED] \
        0 0 0 {{.options seed=1}} {{.options seed=1}} 1 1]

## A SEED ROW AS ngspice READS ITS TEXT. Two runs of each spelling, and beside
## them the run of the number ngspice reads in it.
set SP {}
foreach {tag v} {zero 0 hex 0x10 bin 0b101 eight 08 n8 8 point 12.5 n12 12 exp 1e3 word 5abc n5 5 big 4294967301} {
  dict set SP $tag [list [ns_ordinary nsp${tag}a [list [list name seed value $v]]] \
                         [ns_ordinary nsp${tag}b [list [list name seed value $v]]]]
}
set NV1 [ns_ordinary nspnv {{name seed}}]
## a deck with no seed line at all: a seed row whose value is empty writes none,
## and ASE-L adds none beside a row of that name
set NL0 [ns_ordinary nspnl {{name seed value {}}}]
proc sp_val {tag {i 0}} { global SP ; return [dict get [lindex [dict get $SP $tag] $i] val] }
proc sp_how {tag} { global SP ; return [dict get [lindex [dict get $SP $tag] 0] how] }
puts "MEASURE NS13 simulator=[sim_kind_banner] RTS average of an ordinary run, two runs per seed row:\
 [lmap t_ [dict keys $SP] { format {%s %s,%s} $t_ [sp_val $t_ 0] [sp_val $t_ 1] }] ; a row with no value\
 [dict get $NV1 val] ; a row with an empty value (a deck with no seed line) [dict get $NL0 val]"
set sp_num 1
foreach t_ [dict keys $SP] { foreach i_ {0 1} { if {![string is double -strict [sp_val $t_ $i_]]} { set sp_num 0 } } }
check {NS13 a seed row ngspice skips (0, 0x10, 0b101) is told as that, with the numbers ngspice takes, and the run is the run of a deck with no seed: the same twice where such a deck repeats, afresh where it does not; a row in which ngspice reads a seed (08, 12.5, 1e3, 5abc) is told it repeats, and it does, with the draw of the number ngspice reads there (8, 12, 1, 5); a row with no value is the seed=1 the deck carries; 4294967301 is a seed, the 5 C's atoi folds it to, with the draw of 5; and the skipped rows have teeth where every deck repeats: there the runs of 0x10 and 0b101 are the run of 0 and the run of a deck with no seed line at all (a seed row with an empty value), and the run of 0b101 is not the run of 5 on either kind} \
  [list $KSEED $sp_num [lmap t_ {zero hex bin eight point exp word big} { sp_how $t_ }] \
        [dict get [lindex [dict get $SP hex] 0] said] [dict get [lindex [dict get $SP hex] 0] lines] \
        [lmap t_ {zero hex bin} { expr {[sp_val $t_ 0] eq [sp_val $t_ 1]} }] \
        [lmap t_ {eight point exp word big} { expr {[sp_val $t_ 0] eq [sp_val $t_ 1]} }] \
        [list [expr {[sp_val eight] eq [sp_val n8]}] [expr {[sp_val point] eq [sp_val n12]}] \
              [expr {[sp_val exp] eq [dict get $OD1 val]}] [expr {[sp_val word] eq [sp_val n5]}] [expr {[sp_val big] eq [sp_val n5]}]] \
        [llength [lsort -unique [list [sp_val n8] [sp_val n12] [sp_val n5] [dict get $OD1 val]]]] \
        [dict get [lindex [dict get $SP point] 0] said] \
        [dict get $NV1 how] [dict get $NV1 lines] [expr {[dict get $NV1 val] eq [dict get $OD1 val]}] \
        [list [dict get $NL0 how] [dict get $NL0 lines] [dict get $NL0 rc] [string is double -strict [dict get $NL0 val]]] \
        [list [expr {$KSEED eq {repeats} ? ([sp_val hex] eq [sp_val zero] && [sp_val bin] eq [sp_val zero]) : {afresh}}] \
              [expr {[sp_val bin 0] ne [sp_val n5] && [sp_val bin 1] ne [sp_val n5]}] \
              [expr {$KSEED eq {repeats} ? ([sp_val zero] eq [dict get $NL0 val]) : {afresh}}]]] \
  [list $KSEED 1 {refused refused refused options options options options options} \
        [list {RTS noise is not seeded by this deck: the bench's options set seed to 0x10, which ngspice does not take as a seed (it takes a whole number from 1 to 2147483647), so ngspice 45.2 draws it afresh on every run and a build that seeds its start-up stream from rndseed draws the same on every run; give seed such a number there (Simulation > Options…) and it repeats exactly.}] \
        {{.options seed=0x10}} \
        [lrepeat 3 [expr {$KSEED eq {repeats} ? 1 : 0}]] {1 1 1 1 1} {1 1 1 1 1} 4 \
        [list {RTS noise repeats exactly under the seed.}] options {{.options seed=1}} 1 \
        {none {} 0 1} \
        [list [expr {$KSEED eq {repeats} ? 1 : {afresh}}] 1 [expr {$KSEED eq {repeats} ? 1 : {afresh}}]]]

# ============================================================================
# SC. A SEED THE SHEET ITSELF SETS, UNDER A CAMPAIGN, AGAINST CAMPAIGNS RUN
# ============================================================================
# Item L of the second round. The bench of band ST: a resistor drawn by agauss
# (drawn while the netlist is read) and a random source (drawn during the
# run), two points at one temperature, each campaign run twice. The sheet's
# own text is a seed card, a setseed in its .control lines, or a setseed and
# a reset, as four of the sky130 example benches write it.
## THE CLOSE PASS: `said` is what the RUN said (the `notes` of the runner's
## answer, which are the lines it echoes), not the note asked for beside it:
## the runner asked for its note with no netlist, and a run over a sheet with
## a seed card echoed "ASE-L seeds its points" over decks with the sheet's
## seed alone. `asked` is the note asked for with the netlist; row SC0 holds
## the two equal for every campaign of the band.
set SC_ECHO_DIFFERS {}
proc sc_camp {tag sheet sweep {opts {}}} {
  global scratch SC_ECHO_DIFFERS
  set nl [st_nl $sheet]
  set dir [file join $scratch $tag]
  file delete -force $dir
  file mkdir $dir
  set st [ase::state_default]
  dict set st design [dict create cell rc lib $dir]
  dict set st rundir $dir
  dict set st simulator ngspice
  dict set st save_all_v 1
  dict set st analyses {{type tran enabled 1 step 1u stop 10u}}
  dict set st outputs {{expr v(out) plot 1 save 1}}
  dict set st measurements {{name vmax analysis tran kind max target v(out)} {name rmax analysis tran kind max target v(rnd)}}
  dict set st options $opts
  dict set st sweep $sweep
  set asked [r_ans ase::campaign_notes ngspice $st $nl]
  set r [r_ans ase::campaign_run ngspice $st $nl]
  set status $r
  catch {set status [dict get $r status]}
  set said NO-NOTES-IN-THE-RUNS-ANSWER
  catch {set said [dict get $r notes]}
  if {$said ne $asked} { lappend SC_ECHO_DIFFERS $tag }
  set exits {} ; set ag {} ; set rn {}
  catch {
    foreach row [lrange [ase::campaign_index_read $st] 1 end] {
      lappend exits [lindex $row 2] ; lappend ag [lindex $row 4] ; lappend rn [lindex $row 5]
    }
  }
  set cards {}
  catch {
    foreach sd [lsort [glob -nocomplain -type d [file join [ase::campaign_dir $st] shard-*]]] {
      lappend cards [st_cards [r_slurp [file join $sd rc_ase.spice]]]
    }
  }
  return [dict create status $status exits $exits ag $ag rn $rn cards $cards said [lrange $said 1 end]]
}
## One campaign run twice: `{ok agauss-values random-values repeats cards said}`.
proc sc_two {tag sheet sweep {opts {}}} {
  set a [sc_camp ${tag}a $sheet $sweep $opts] ; set b [sc_camp ${tag}b $sheet $sweep $opts]
  set num 1
  foreach v [concat [dict get $a ag] [dict get $a rn] [dict get $b ag] [dict get $b rn]] {
    if {![string is double -strict $v]} { set num 0 }
  }
  set ok [expr {[dict get $a status] eq {done} && [dict get $b status] eq {done}
                && [dict get $a exits] eq {0 0} && [dict get $b exits] eq {0 0}
                && [llength [dict get $a ag]] == 2 && $num}]
  return [dict create ok $ok ag [dict get $a ag] rn [dict get $a rn] \
            rep [expr {[dict get $a ag] eq [dict get $b ag] && [dict get $a rn] eq [dict get $b rn]}] \
            four [llength [lsort -unique [concat [dict get $a ag] [dict get $b ag]]]] \
            cards [dict get $a cards] said [dict get $a said]]
}
proc sc_same {l} { return [expr {[lindex $l 0] eq [lindex $l 1]}] }
set SC_S [dict create enabled 1 seed 500 axes $NS_AXES]
set SC_N [dict create enabled 1 axes $NS_AXES]
set SCP5 [sc_two scp5 plain $SC_S] ; set SCPN [sc_two scpn plain $SC_N]
set SCC5 [sc_two scc5 card $SC_S]  ; set SCCN [sc_two sccn card $SC_N]
set SCS5 [sc_two scs5 ss $SC_S]    ; set SCSN [sc_two scsn ss $SC_N]
set SCR5 [sc_two scr5 ssr $SC_S]   ; set SCRN [sc_two scrn ssr $SC_N]
puts "MEASURE SC simulator=[sim_kind_banner] agauss / random source at two points (each campaign twice):\
 no sheet text, Seed 500 [dict get $SCP5 ag] / [dict get $SCP5 rn], no Seed [dict get $SCPN ag] / [dict get $SCPN rn] ;\
 seed card, Seed 500 [dict get $SCC5 ag] / [dict get $SCC5 rn], no Seed [dict get $SCCN ag] / [dict get $SCCN rn] ;\
 setseed, Seed 500 [dict get $SCS5 ag] / [dict get $SCS5 rn], no Seed [dict get $SCSN ag] / [dict get $SCSN rn] ;\
 setseed and reset, Seed 500 [dict get $SCR5 ag] / [dict get $SCR5 rn], no Seed [dict get $SCRN ag] / [dict get $SCRN rn]"
set SC_ABOVE {campaign: the sheet has a seed card of its own (seed=42): each point's deck carries the campaign's seed above it, and ngspice takes the first seed card it reads, so the campaign's seed decides; ngspice warns that it found more than one}
set SC_SEEDED {campaign: seeded from 500; shard N is seeded 500+N, so a single point can be re-run on its own and give the same answer}
set SC_BARE {campaign: the sheet's own .control lines run "setseed 42", which no seed card reaches: what ngspice draws during the run (random sources, RTS noise) follows it and is the same at every point; what it draws while it reads the netlist (agauss and its like) follows the seed card of the point's deck, where ngspice takes one}
check {SC1 a seed card on the sheet (.option seed=42) under a campaign seeded 500: the campaign's seed wins at its points, which draw the values of the same campaign on a sheet with no card (another at each point, the same in the second run); each deck carries the campaign's card on the line under the title and the sheet's card under it; and the note says so} \
  [list [dict get $SCP5 ok] [dict get $SCC5 ok] [sc_same [dict get $SCC5 ag]] [dict get $SCC5 rep] \
        [expr {[dict get $SCC5 ag] eq [dict get $SCP5 ag]}] [expr {[dict get $SCC5 rn] eq [dict get $SCP5 rn]}] \
        [dict get $SCC5 cards] [lindex [dict get $SCC5 said] 0] [lindex [dict get $SCC5 said] end]] \
  [list 1 1 0 1 1 1 {{{2:.options seed=500} {3:.option seed=42}} {{2:.options seed=501} {3:.option seed=42}}} $SC_SEEDED $SC_ABOVE]
check {SC2 the same card under a campaign with no Seed: the card stands, ASE-L adds no seed beside it, every point draws alike under it in both runs, and the note says that and names the cure; the values are not those of a point seeded by ASE-L} \
  [list [dict get $SCCN ok] [sc_same [dict get $SCCN ag]] [sc_same [dict get $SCCN rn]] [dict get $SCCN rep] \
        [dict get $SCCN cards] [dict get $SCCN said] \
        [expr {[lindex [dict get $SCCN ag] 0] ni [dict get $SCPN ag]}]] \
  [list 1 1 1 1 {{{2:.option seed=42}} {{2:.option seed=42}}} \
        [list {campaign: this campaign has no seed of its own and the netlist itself sets seed to 42 on a card of the sheet, which every point's deck carries: what follows the seed is drawn the same at every point and on every run; give the campaign a seed and each point gets its own draw, the same on every run}] 1]
check {SC3 a setseed in the sheet's own .control lines, with no reset: what is drawn while the netlist is read follows the seed of each point's deck (the values of the sheet with no seed text, under Seed 500 and under ASE-L's default), what is drawn during the run follows the setseed and is one value at every point, in every run and under either campaign; the note says both} \
  [list [dict get $SCS5 ok] [dict get $SCSN ok] [dict get $SCPN ok] \
        [expr {[dict get $SCS5 ag] eq [dict get $SCP5 ag]}] [expr {[dict get $SCSN ag] eq [dict get $SCPN ag]}] \
        [sc_same [dict get $SCS5 rn]] [sc_same [dict get $SCSN rn]] \
        [expr {[dict get $SCS5 rn] eq [dict get $SCSN rn]}] [expr {[dict get $SCS5 rn] ne [dict get $SCP5 rn]}] \
        [dict get $SCS5 rep] [dict get $SCSN rep] \
        [lmap c_ [dict get $SCSN cards] { lmap x_ $c_ { regsub {^[0-9]+:} $x_ {} } }] \
        [lindex [dict get $SCS5 said] end] [lindex [dict get $SCSN said] 0] [lindex [dict get $SCSN said] end]] \
  [list 1 1 1 1 1 1 1 1 1 1 1 {{{.options seed=1}} {{.options seed=2}}} $SC_BARE $NS_SAID $SC_BARE]
check {SC4 a setseed and a reset, as the sky130 example benches write it: under a campaign seeded 500 the re-read takes the deck's seed card again, so both kinds of draw are those of the sheet with no seed text and differ from point to point; under a campaign with no Seed ASE-L adds no seed (the bench re-draws under its own), every point draws alike in both runs, and the note says that and names the cure} \
  [list [dict get $SCR5 ok] [dict get $SCRN ok] \
        [expr {[dict get $SCR5 ag] eq [dict get $SCP5 ag]}] [expr {[dict get $SCR5 rn] eq [dict get $SCP5 rn]}] [dict get $SCR5 rep] \
        [lindex [dict get $SCR5 said] end] \
        [sc_same [dict get $SCRN ag]] [sc_same [dict get $SCRN rn]] [dict get $SCRN rep] [dict get $SCRN cards] \
        [dict get $SCRN said]] \
  [list 1 1 1 1 1 \
        {campaign: the sheet's own .control lines run "setseed 42" and then re-read the circuit: ngspice takes the seed card of the deck again at every re-read, so what it draws after one follows the seed card of the point's deck, not the setseed} \
        1 1 1 {{} {}} \
        [list {campaign: this campaign has no seed of its own, and the bench's own control lines seed the simulator themselves (setseed 42)} \
              {campaign: the sheet's own .control lines run "setseed 42" and then re-read the circuit, and ngspice takes no seed card from the points' decks: every point draws alike under that setseed, on every run; type a Seed and each point gets its own draw}]]

# ============================================================================
# SC5 to SC12, SC0. THE CLOSE PASS: RUNS FOR THE STATES NO RUN HELD
# ============================================================================
# Band ST holds the sentences against a reader of the suite's own, which has
# the blind spots of the code it judges. These rows run: a seed row of the
# options together with a seed card on the sheet, the ordinary run's line for
# a card and for a setseed, a card that asks for a new seed, a card inside a
# subcircuit, `reset` before `setseed`, `option seed=` inside .control, and a
# card in an included file (read, and too large to be read).
proc sc_ord {tag sheet opts} {
  global scratch ST_ROW
  set nl [st_nl $sheet]
  set st [ase::state_default]
  dict set st design [dict create lib zzlib cell scb view schematic]
  dict set st rundir [file join $scratch $tag]
  dict set st simulator ngspice
  dict set st options $opts
  dict set st analyses {{type tran enabled 1 step 1u stop 10u}}
  dict set st outputs {{expr v(out) plot 1 save 1}}
  dict set st measurements {{name vmax analysis tran kind max target v(out)} {name rmax analysis tran kind max target v(rnd)}}
  set rd [ase::rundir $st]
  file delete -force $rd
  file mkdir $rd
  set nlf [file join $rd scb.spice]
  set fd [open $nlf w] ; puts -nonewline $fd $nl ; close $fd
  set sst $st
  dict set sst analyses [list $ST_ROW]
  set said NOREPORT
  catch {set said [dict get [ase::stimuli_seed_report ngspice $sst $ST_ROW $nl] sentences]}
  set rc NORUN
  if {[catch {set rc [ase::wait [ase::run_deck $st $nlf]]} e]} { set rc "RAISED:$e" }
  set ag NOVALUE ; set rn NOVALUE
  foreach f [lsort [glob -nocomplain -type f [file join $rd *]]] {
    if {[string match *.raw $f] || [file size $f] > 400000} { continue }
    set t [r_slurp $f]
    if {[regexp -line {^\s*vmax\s*=\s*(\S+)} $t -> v]} { set ag $v }
    if {[regexp -line {^\s*rmax\s*=\s*(\S+)} $t -> v]} { set rn $v }
  }
  return [dict create rc $rc ag $ag rn $rn said $said]
}
proc sc_num {args} {
  foreach d $args { foreach k {ag rn} { foreach v [dict get $d $k] { if {![string is double -strict $v]} { return 0 } } } }
  return 1
}
set SC_SHEET_LINE {RTS noise repeats exactly under the seed the netlist itself sets (seed=42 on a card of the sheet), which ngspice takes before a row of Simulation > Options…; change it on the sheet.}
set SC_SETSEED_LINE {RTS noise repeats exactly under the setseed of the sheet's own .control lines (setseed 42): what ngspice draws during the run follows that, whatever seed the deck carries; change it on the sheet.}
set SC_CARD_NOTE {campaign: this campaign has no seed of its own and the netlist itself sets seed to 42 on a card of the sheet, which every point's deck carries: what follows the seed is drawn the same at every point and on every run; give the campaign a seed and each point gets its own draw, the same on every run}
set OC0 [sc_ord soc0 card {}]
set OC7 [sc_ord soc7 card {{name seed value 7}}]
set OC8 [sc_ord soc8 card {{name seed value 8}}]
set OP7 [sc_ord sop7 plain {{name seed value 7}}]
set SCO7 [sc_two sco7 card $SC_N {{name seed value 7}}]
set SCO5 [sc_two sco5 card $SC_S {{name seed value 7}}]
puts "MEASURE SC5 simulator=[sim_kind_banner] ordinary run, agauss / random source: sheet card and no row [dict get $OC0 ag] / [dict get $OC0 rn],\
 row 7 [dict get $OC7 ag] / [dict get $OC7 rn], row 8 [dict get $OC8 ag] / [dict get $OC8 rn] ; no card, row 7 [dict get $OP7 ag] / [dict get $OP7 rn] ;\
 points, card and row 7: no Seed [dict get $SCO7 ag], Seed 500 [dict get $SCO5 ag]"
check {SC5 a seed row of the options together with a seed card on the sheet: an ordinary run draws the card's values whatever the row holds (none, 7, 8), not the row's, and the Tran form's line says the card is taken before the row; the points of a campaign with no Seed draw alike under the card and are told so, those of a campaign seeded 500 draw the values of a sheet with no card} \
  [list [sc_num $OC0 $OC7 $OC8 $OP7] [list [dict get $OC0 rc] [dict get $OC7 rc] [dict get $OC8 rc]] \
        [expr {[dict get $OC7 ag] eq [dict get $OC0 ag] && [dict get $OC8 ag] eq [dict get $OC0 ag]}] \
        [expr {[dict get $OC7 rn] eq [dict get $OC0 rn] && [dict get $OC8 rn] eq [dict get $OC0 rn]}] \
        [expr {[dict get $OC0 ag] eq [lindex [dict get $SCCN ag] 0]}] [expr {[dict get $OP7 ag] ne [dict get $OC7 ag]}] \
        [dict get $OC7 said] \
        [dict get $SCO7 ok] [sc_same [dict get $SCO7 ag]] [dict get $SCO7 rep] [expr {[dict get $SCO7 ag] eq [dict get $SCCN ag]}] \
        [lindex [dict get $SCO7 said] 0] \
        [dict get $SCO5 ok] [expr {[dict get $SCO5 ag] eq [dict get $SCP5 ag]}] [dict get $SCO5 rep]] \
  [list 1 {0 0 0} 1 1 1 1 [list $SC_SHEET_LINE] 1 1 1 1 $SC_CARD_NOTE 1 1 1]
set OS7 [sc_ord sos7 ss {{name seed value 7}}]
set OS8 [sc_ord sos8 ss {{name seed value 8}}]
check {SC6 the ordinary run's line for a setseed on the sheet: what is drawn during the run is the setseed's under seed 7 and under seed 8 in the options (one value, the one the points drew), what is drawn while the netlist is read follows the row (two values), and the line says so} \
  [list [sc_num $OS7 $OS8] [expr {[dict get $OS7 rn] eq [dict get $OS8 rn]}] \
        [expr {[dict get $OS7 rn] eq [lindex [dict get $SCS5 rn] 0]}] \
        [expr {[dict get $OS7 ag] ne [dict get $OS8 ag]}] [dict get $OS7 said]] \
  [list 1 1 1 1 [list $SC_SETSEED_LINE]]
set OR1 [sc_ord sor1 rcard {}]
set OR2 [sc_ord sor2 rcard {{name seed value 7}}]
set SCRC [sc_two scrc rcard $SC_N]
check {SC7 a card on the sheet that asks for a new seed at every start (.option seed=random): two ordinary runs draw two values, with a seed row in the options too, and the line says the sheet's card is why; the points of a campaign with no Seed draw four values in two points and two runs and are told they are drawn afresh} \
  [list [sc_num $OR1 $OR2] [expr {[dict get $OR1 ag] ne [dict get $OR2 ag]}] [dict get $OR2 said] \
        [dict get $SCRC ok] [dict get $SCRC four] [lindex [dict get $SCRC said] 0]] \
  [list 1 1 [list {RTS noise is drawn afresh on every run, because the netlist itself sets seed to random on a card of the sheet, which ngspice takes before a row of Simulation > Options…; give it a number on the sheet and it repeats exactly.}] \
        1 4 {campaign: this campaign has no seed of its own and the netlist itself sets seed to random on a card of the sheet, which every point's deck carries: what follows the seed is drawn afresh at every point and on every run; give the campaign a seed and each point gets its own draw, the same on every run}]
set SCSB [sc_two scsb sub $SC_N]
check {SC8 a seed card inside a subcircuit is no seed of the sheet (ngspice does not take it there): a campaign with no Seed is seeded by ASE-L as on a sheet with no seed text, its points draw the values of that sheet, and it is told that} \
  [list [dict get $SCSB ok] [expr {[dict get $SCSB ag] eq [dict get $SCPN ag]}] [expr {[dict get $SCSB rn] eq [dict get $SCPN rn]}] \
        [dict get $SCSB rep] [lindex [dict get $SCSB said] 0] \
        [r_ans ase::seed_source ngspice [st_state {} {}] [st_nl sub]]] \
  [list 1 1 1 1 $NS_SAID {default 1}]
set SCRS [sc_two scrs rss $SC_S]
check {SC9 reset BEFORE setseed on the sheet: the setseed is the last word, so what is drawn during the run is its value at every point (the value of a setseed alone) while what is drawn as the netlist is read follows the points' seeds; the note is the one of a setseed with no re-read after it} \
  [list [dict get $SCRS ok] [expr {[dict get $SCRS ag] eq [dict get $SCP5 ag]}] [sc_same [dict get $SCRS rn]] \
        [expr {[dict get $SCRS rn] eq [dict get $SCS5 rn]}] [dict get $SCRS rep] [lindex [dict get $SCRS said] end]] \
  [list 1 1 1 1 1 $SC_BARE]
set SCCO [sc_two scco copt $SC_S]
puts "MEASURE SC10 simulator=[sim_kind_banner] option seed=42 inside .control under Seed 500: agauss [dict get $SCCO ag], random source [dict get $SCCO rn]"
check {SC10 a line that sets the seed option inside the sheet's .control (option seed=42) under a campaign seeded 500: what is drawn as the netlist is read follows the points' seeds; what is drawn during the run is one of the two things measured (one value at both points on a build that takes the line as a seed, the points' own values on one that does not); and the note says the line is there, that builds differ, and what to do} \
  [list [dict get $SCCO ok] [expr {[dict get $SCCO ag] eq [dict get $SCP5 ag]}] \
        [expr {[sc_same [dict get $SCCO rn]] || [dict get $SCCO rn] eq [dict get $SCP5 rn]}] [dict get $SCCO rep] \
        [lindex [dict get $SCCO said] end]] \
  [list 1 1 1 1 {campaign: the bench's own control lines set the seed option themselves ("option seed=42"): ngspice builds differ in what that seeds, and on some of them what is drawn during the run is then the same at every point; take the line out, or check the spread of the points}]
## An included file with a seed card: one the scan reads, and one past the
## size the scan takes for a model library (ase::run_seed_include_max).
set sc_small [file join $scratch sc_corner.cir]
set fd [open $sc_small w] ; puts $fd "* a corner file\n.option seed=42" ; close $fd
set sc_big [file join $scratch sc_models.cir]
set fd [open $sc_big w]
puts $fd "* a file past the size the scan reads"
puts -nonewline $fd [string repeat "* [string repeat x 76]\n" [expr {[r_ans ase::run_seed_include_max] / 79 + 2}]]
puts $fd ".option seed=42"
close $fd
set SCI5 [sc_two sci5 inc:$sc_small $SC_S]
set SCIN [sc_two scin inc:$sc_small $SC_N]
set SCU5 [sc_two scu5 inc:$sc_big $SC_S]
check {SC11 a seed card in a file the netlist includes, which the scan reads: under a campaign seeded 500 the campaign's card is written above the include line and wins (the values of a sheet with no card) and the note names the file; with no Seed the file's card stands, the points draw alike under it and are told so, with the file's name} \
  [list [dict get $SCI5 ok] [expr {[dict get $SCI5 ag] eq [dict get $SCP5 ag]}] [dict get $SCI5 rep] \
        [lindex [lindex [dict get $SCI5 cards] 0] 0] [lindex [dict get $SCI5 said] end] \
        [dict get $SCIN ok] [expr {[dict get $SCIN ag] eq [dict get $SCCN ag]}] [lindex [dict get $SCIN said] 0]] \
  [list 1 1 1 {2:.options seed=500} \
        {campaign: the netlist includes a file with a seed card (seed=42 in sc_corner.cir): each point's deck carries the campaign's seed above it, and ngspice takes the first seed card it reads, so the campaign's seed decides; ngspice warns that it found more than one} \
        1 1 {campaign: this campaign has no seed of its own and the netlist itself sets seed to 42 in sc_corner.cir, a file it includes, which every point's deck carries: what follows the seed is drawn the same at every point and on every run; give the campaign a seed and each point gets its own draw, the same on every run}]
check {SC12 an included file the scan does not read (larger than the size it takes for a model library): the note of a campaign seeded 500 ends with the clause that the file was not read and may set a seed, and here it does: every point draws alike under the file's card} \
  [list [expr {[file size $sc_big] > [r_ans ase::run_seed_include_max]}] [dict get $SCU5 ok] \
        [sc_same [dict get $SCU5 ag]] [expr {[dict get $SCU5 ag] eq [dict get $SCCN ag]}] [lindex [dict get $SCU5 said] 0]] \
  [list 1 1 1 1 {campaign: seeded from 500; shard N is seeded 500+N, so a single point can be re-run on its own and give the same answer; an included file that was not read (sc_models.cir) may set a seed of its own, which the simulator would take first: every point would then draw alike under it}]
## SC13 -- THE SECOND LOOK: A DOT CARD INSIDE THE SHEET'S .control LINES. ngspice
## takes `.option seed=42` written between .control and .endc as a card of
## the deck, so it is the sheet's seed card like one outside the block: the
## campaign's card goes above it and the sentences are the sheet card's. And
## a comment after the name of an included file does not hide the file.
set SCD5 [sc_two scd5 cdot $SC_S]
set SCDN [sc_two scdn cdot $SC_N]
puts "MEASURE SC13 simulator=[sim_kind_banner] .option seed=42 inside .control: Seed 500 [dict get $SCD5 ag] / [dict get $SCD5 rn], no Seed [dict get $SCDN ag] / [dict get $SCDN rn]"
check {SC13 a dot card .option seed=42 inside the sheet's .control lines is a seed card of the netlist: under a campaign seeded 500 the campaign's card is on the line under the title and wins (the values of a sheet with no card, for both kinds of draw) and the note is the one of a sheet card, with no sentence about a seed option set by control lines; with no Seed the card stands, the points draw alike under it and are told so; the readers answer it as a card and not as a control line; and an included file named with a comment behind it is read} \
  [list [dict get $SCD5 ok] [expr {[dict get $SCD5 ag] eq [dict get $SCP5 ag]}] [expr {[dict get $SCD5 rn] eq [dict get $SCP5 rn]}] \
        [dict get $SCD5 rep] [lindex [lindex [dict get $SCD5 cards] 0] 0] [lrange [dict get $SCD5 said] 3 end] \
        [dict get $SCDN ok] [expr {[dict get $SCDN ag] eq [dict get $SCCN ag]}] [dict get $SCDN said] \
        [string trim [r_ans ase::run_seed_card ngspice [st_nl cdot]]] [r_ans ase::run_seed_stream ngspice [st_state {} {}] [st_nl cdot]] \
        [r_ans ase::run_seed_scan ngspice "* t\n.include $sc_small \$ my corner file\nr1 a 0 1k\n.end\n"]] \
  [list 1 1 1 1 {2:.options seed=500} [list $SC_ABOVE] \
        1 1 [list $SC_CARD_NOTE] \
        {.option seed=42} {} [dict create card {.option seed=42} file $sc_small unread {}]]
check {SC0 what each campaign of this band echoed when it ran (the notes of the runner's answer) is the note asked for with that run's netlist: no run said one thing over decks that carry another} \
  $SC_ECHO_DIFFERS {}

# ============================================================================
# HR1. THE CAMPAIGN FORM'S OWN RUN, ON A SHEET WITH A SEED CARD (display only)
# ============================================================================
# The close pass. A schematic with a code block `.option seed=42`, Simulation >
# Campaign, the Seed box empty, Run. Before the run the bench has no netlist:
# the note line must not say what a sheet with no seed gets. The run's echo is
# held against the decks of that run.
if {[info exists ::has_x] && [info commands winfo] ne {}} {
  set ::HR_ECHOED {}
  rename ::ase::echo ::ase::hr_echo_real
  proc ::ase::echo {msg {tag {}}} { lappend ::HR_ECHOED $msg ; return [::ase::hr_echo_real $msg $tag] }
  set hr_lib [file join $scratch hrlib]
  file mkdir [file join $hr_lib bench schematic]
  set f [::open [file join $hr_lib bench schematic bench.sch] w]
  puts -nonewline $f "v {xschem version=3.4.8 file_version=1.3}
G {}
K {}
V {}
S {}
E {}
N 600 -330 700 -330 {lab=A}
C {devices/vsource} 600 -300 0 0 {name=V1 value=\"'agauss(1,0.1,1)'\"}
C {devices/gnd} 600 -270 0 0 {name=GND1 lab=GND}
C {devices/lab_wire} 650 -330 0 0 {name=lA lab=A}
C {devices/code_shown} 900 -300 0 0 {name=s1 only_toplevel=false value=\".option seed=42\"}
"
  ::close $f
  set f [::open [file join $scratch hr_library.defs] w]
  puts $f "DEFINE hrlib $hr_lib"
  puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
  ::close $f
  set ::XSCHEM_LIBRARY_DEFS [file join $scratch hr_library.defs]
  set ::library_registry_defs_only 1
  set ::XSCHEM_LIBRARY_PATH {}
  set hr_got RAISED
  catch {
    library_new_view hrlib bench ngspice_state1 ngspice_state1
    set hr_path [xschem cellview_path hrlib/bench ngspice_state1]
    set hr_key [ase::session_key hrlib bench ngspice_state1]
    ase::session_open $hr_key [file normalize $hr_path]
    set hr_st [ase::session_state $hr_key]
    dict set hr_st rundir [file join $scratch hr_run]
    dict set hr_st simulator ngspice
    dict set hr_st analyses {{type tran enabled 1 step 1u stop 10u}}
    dict set hr_st outputs {{expr v(a) plot 1 save 1}}
    dict set hr_st measurements {{name vmax analysis tran kind max target v(a)}}
    dict set hr_st sweep [dict create enabled 1 axes {{kind temp values {27 27}}}]
    ase::session_update $hr_key $hr_st
    ase::open_state hrlib bench ngspice_state1
    update
    set hr_top [ase::ui::window_for $hr_key]
    $hr_top.mb.sim invoke [ase::ui::lbl_camp_menu]
    update
    set hr_w $hr_top.camp
    set hr_before [$hr_w.note cget -text]
    set ::HR_ECHOED {}
    set hr_res [ase::ui::camp_run $hr_key]
    update
    set hr_after [$hr_w.note cget -text]
    set hr_vals {} ; set hr_cards {}
    set hr_st2 [ase::session_state $hr_key]
    foreach row [lrange [ase::campaign_index_read $hr_st2] 1 end] { lappend hr_vals [lindex $row end] }
    foreach sd [lsort [glob -nocomplain -type d [file join [ase::campaign_dir $hr_st2] shard-*]]] {
      foreach dk [glob -nocomplain [file join $sd *_ase.spice]] {
        lappend hr_cards [lmap c_ [st_cards [r_slurp $dk]] { regsub {^[0-9]+:} $c_ {} }]
      }
    }
    set hr_seedsaid {}
    foreach m $::HR_ECHOED { if {[string match {ase: campaign: this campaign has no seed*} $m]} { lappend hr_seedsaid [string range $m 5 end] } }
    set hr_got [list [dict get $hr_res status] \
      [regexp -all {so ASE-L seeds its points from 1; shard N} $hr_before] \
      [expr {[string first {what the sheet sets is known once the netlist is made (Netlist, or Run)} $hr_before] >= 0}] \
      $hr_seedsaid $hr_cards \
      [expr {[llength $hr_vals] == 2 && [string is double -strict [lindex $hr_vals 0]] && [lindex $hr_vals 0] eq [lindex $hr_vals 1]}] \
      [expr {[string first $SC_CARD_NOTE $hr_after] >= 0}]]
  } hr_err
  if {$hr_got eq {RAISED}} { set hr_got "RAISED:$hr_err" }
  ## HR2 to HR4 -- THE SECOND LOOK: THE FORM DOES NOT TRUST A NETLIST THAT MAY BE
  ## OLDER THAN THE SHEET. The same bench, its netlist just made by the run
  ## above. The note line is read from the widget after each step.
  set HR_UNKNOWN {campaign: this campaign has no seed of its own and the bench's options set none: unless the sheet itself sets a seed, ASE-L seeds its points from 1 (shard N is seeded 1+N) and each point has its own draw, the same on every run; what the sheet sets is known once the netlist is made (Netlist, or Run)}
  proc hr_seedline {w} {
    foreach l [split [$w.note cget -text] "\n"] {
      if {[string match {campaign: this campaign has no seed*} $l]} { return $l }
    }
    return NO-SEED-SENTENCE-IN-THE-NOTE
  }
  set hr2 RAISED ; set hr3 RAISED ; set hr4 RAISED
  catch {
    ## HR2: an unmodified sheet and a fresh netlist: the note reads it
    ase::ui::camp_sync $hr_key ; update
    set hr2 [list [xschem get modified] [ase::ui::netlist_stale $hr_key] [hr_seedline $hr_w]]
    ## HR3: the card is taken off the sheet after that netlist
    xschem set readonly 0
    xschem unselect_all ; xschem select instance s1 ; xschem delete
    ase::ui::camp_sync $hr_key ; update
    set hr3 [list [xschem get modified] [ase::ui::netlist_stale $hr_key] [hr_seedline $hr_w]]
    ## HR4: saved, run again (a netlist with no card, which the note reads),
    ## then a card is put on the sheet
    xschem save
    set hr_res2 [ase::ui::camp_run $hr_key]
    update
    ase::ui::camp_sync $hr_key ; update
    set hr4a [list [dict get $hr_res2 status] [xschem get modified] [ase::ui::netlist_stale $hr_key] [hr_seedline $hr_w]]
    xschem instance devices/code_shown 900 -100 0 0 {name=s2 only_toplevel=false value=".option seed=42"}
    ase::ui::camp_sync $hr_key ; update
    set hr4 [list $hr4a [xschem get modified] [ase::ui::netlist_stale $hr_key] [hr_seedline $hr_w]]
    xschem set modified 0
  } hr_err2
  catch {xschem set modified 0}
  catch {destroy $hr_w} ; catch {destroy $hr_top}
  catch {update}
  rename ::ase::echo {}
  rename ::ase::hr_echo_real ::ase::echo
  check {HR1 the Campaign form on a sheet with a code block .option seed=42, the Seed box empty: before the run (no netlist of the bench yet) the note line does not say that ASE-L seeds the points and says that what the sheet sets is known once the netlist is made; Run echoes that the netlist itself sets seed to 42 and the points draw the same, both decks carry the sheet's card and no seed of ASE-L's, both points draw one value, and the note line then says what the run said} \
    $hr_got [list done 0 1 [list $SC_CARD_NOTE] {{{.option seed=42}} {{.option seed=42}}} 1 1]
  check {HR2 an unmodified sheet with a netlist just made (the sheet has the card): the form's note reads that netlist and says the netlist itself sets seed to 42 and the points draw the same} \
    $hr2 [list 0 0 $SC_CARD_NOTE]
  check {HR3 the card taken off the sheet after that netlist (the sheet has unsaved changes): the form does not read the old netlist, which still holds the card; the note says what is known without it and that what the sheet sets is known once the netlist is made} \
    $hr3 [list 1 1 $HR_UNKNOWN]
  check {HR4 that sheet saved and run again (the netlist has no card: the note reads it and says ASE-L seeds the points), then a card put on the sheet after that netlist: the form does not read the old netlist, and the note no longer says that ASE-L seeds the points whatever the sheet holds} \
    $hr4 [list [list done 0 0 $NS_SAID] 1 1 $HR_UNKNOWN]
} else {
  puts "skip: HR1 HR2 HR3 HR4 the Campaign form's own Run on a sheet with a seed card, and its note over a netlist older than the sheet, need a display"
}

r_finish
