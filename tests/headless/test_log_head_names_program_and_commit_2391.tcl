# test_log_head_names_program_and_commit_2391.tcl -- issue 2391: the head of a session log
# names the program that wrote it and the commit that program was built from.
#
# The head held a title line, the command as it was typed (`# launch:`) and the folder
# (`# cwd:`): a log found later did not say WHICH xschem had written it (a name typed bare, a
# link and a relative path all hide the file), nor what that program was built from. Now two
# comment lines follow the folder's: `# executable:` with the real file the program runs from,
# and `# version:` with the version and the commit recorded at the build. The version option
# prints the same commit on a line of its own, and a script reads it with
# `xschem get build_commit`.
#
# Every row about a log is a SECOND XSCHEM (a fresh one, with no display of its own) that
# writes a session log into its own folder; no row holds a commit, only the form of the word.
#   H1-H4  the head of a fresh log: five lines in their order; the first three as they were;
#          the two new ones each one comment; the executable line names the real file
#   P1-P3  a start through a symbolic link, by a bare name on a PATH of the row's own, by a
#          relative path: the real file
#   P4 P5  the real file in a folder whose name holds a space and a brace; in a folder whose
#          name holds a line end and under a name that ends in a backslash: one comment line
#   F1 F2  started IN a folder whose name holds a line end and a command after it: the folder's
#          line is one comment, and the log given again runs nothing of the name
#   F3     the same with a carriage return in the folder's name, given again through the door
#          (Tcl's `source` takes a carriage return for a line end where `eval` does not)
#   X1-X3  the byte 0x1a, at which Tcl's `source` ends a file: in the executable's line alone
#          (the real file in such a folder, started through a link of a plain name), in the
#          folder's name, in the program's path as it was typed: written as four characters,
#          and the log given again through the door runs the session's line
#   V1-V5  the version line equals what the script reads and what the version option prints;
#          the first line of the version option is as it was; the word's alphabet; the
#          version option alone with --logdir beside it opens no log and makes no folder;
#          with a script or a command to run after it, it writes the session's log
#   S1-S7  the word build_commit.sh prints: in this tree; in a folder that is no checkout; with
#          no git on the PATH; given from outside; in a checkout of the row's own with nothing
#          changed, with a tracked file changed outside the folder, with a file that is not
#          tracked, with a tracked file changed in the folder (the mark)
#   S8 S9  the script only reads the checkout: git's index is the same file after it where a
#          tracked file's time changed and its bytes did not; with a lock file standing in
#          the checkout the word comes out and the lock file stands
#   S10-S13 the script where git's environment is set: GIT_DIR as a git started with
#          --git-dir hands it to its hooks, and as the hooks of a linked worktree get it;
#          a GIT_DIR that names another repository; both names set to this checkout; a
#          folder that no checkout tracks with GIT_DIR naming a repository
#   S15    GIT_WORK_TREE and GIT_INDEX_FILE naming wrong places: the checkout's commit
#   S14    the abbreviation's length is git's own (core.abbrev 5 in the row's checkout)
#   B0-B6  the rule of src/Makefile, run in this suite's folder with a text given from outside:
#          the same bytes twice; the text in the log's head, in the version option, in the
#          script's answer; make finds nothing to do right after the build
#   B7-B9  the same rule in a small build of the rows' own (two objects, two run-time files,
#          every file's time SET, no wait): a run-time file changed, an object written again,
#          the script changed: make has one thing to compile, and the link; a run-time file
#          that is not there: one line that names it and the cure, and the build goes on
#   B10    a make told to make everything again (-B) says that line of no file that is there
#   A1     Help > About XSCHEM shows the commit under the version, and its Close button is
#          viewable and whole (the display; a `skip:` where there is none)
#   R1 R2  a log given again in a fresh xschem through the door (the door's own answer is
#          read) ends where its session ended; nothing of a folder's name is carried out
#   L1     this xschem's own session log (the arm with a session log; a `skip:` elsewhere)
#   Z      nothing of the second xschems is left under their folders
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
set scratch [test_scratch log_head_2391]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
# a path with every symbolic link in it followed, the last name's too
proc realfile {p} { return [file dirname [file normalize [file join $p __none__]]] }
# the words of a command as the launch line writes them
proc launch_words {words} {
  set o {}
  foreach w $words {
    set t [string map [list \n {\n} \r {\r} $::SUB {\x1a}] $w]
    if {$w eq {} || [regexp {[ \t]} $w]} { lappend o "{$t}" } else { lappend o $t }
  }
  return [join $o { }]
}
# the lines of a second xschem's log; its head is the first five
proc loglines {tag} {
  set lf [lindex [glob -nocomplain -directory [file join $::scratch $tag logdir] *] 0]
  if {$lf eq {}} { return {} }
  return [split [string trimright [rbin $lf] \n] \n]
}
proc logfile {tag} { return [lindex [glob -nocomplain -directory [file join $::scratch $tag logdir] *] 0] }
# a text given to a fresh interpreter with one command after it: {the command after it ran,
# the name a folder of this suite would set is there}. A comment runs nothing and ends at its
# own line's end. The interpreter is a safe one: a text that is no comment can set a name
# there and can open no file.
proc as_comment {text} {
  set i [interp create -safe]
  set rc [catch {$i eval "$text\nset probe_after 1"}]
  set r [list [expr {!$rc && [$i eval {info exists probe_after}]}] [$i eval {info exists T_INJECTED}]]
  interp delete $i
  return $r
}
# the form of the word of a build that was given no text: the abbreviated commit, with the
# mark or without, or the word for "not known". The abbreviation's length is git's own
# (core.abbrev): from the least git takes, four, to a whole name
proc word_form {w} { return [regexp {^([0-9a-f]{4,40}\+?|unknown)$} $w] }
# the byte at which Tcl's `source` ends a file (Ctrl-Z)
set SUB [format %c 26]
# the status a command ends with (0, or the child's own), where `catch` would only say "not 0"
proc status_of {cmd} {
  if {![catch {uplevel #0 $cmd}]} { return 0 }
  return [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : -1}]
}

set XS [info nameofexecutable]
set REAL [realfile $XS]
set SHARE $::XSCHEM_SHAREDIR
set SCRATCH [realfile $scratch]

# A SECOND XSCHEM, started in <cwd> by the words <prog> as a shell starts a program (a bare
# name is looked up on the PATH, with <pathpre> before it), with no display, with a session
# log in <its folder>/logdir. It reports what a script reads, draws one wire and writes the
# wire's line, then runs <body>. Returns {status, report lines}. Every one runs under `timeout`.
# <first>: words put right after the program's name, before the others.
set ::children {}
proc child {tag cwd prog {pathpre {}} {body {}} {from {}} {first {}}} {
  set dir [file join $::SCRATCH $tag]
  if {[file exists $dir]} { error "child: the folder of `$tag` is there already (a tag is used once in a run)" }
  file mkdir $dir [file join $dir logdir] [file join $dir tmp]
  lappend ::children $tag
  set pre [string map [list @DIR@ $dir @FROM@ $from] {
set d {@DIR@}
set from {@FROM@}
set no_recent_files 1 ; set ::autosave_backup 0
set ::XSCHEM_TMP_DIR [file join $d tmp]
proc rep {s} { set f [open [file join $::d report.txt] a] ; puts $f $s ; close $f }
proc leave {} { catch { xschem set_modify 0 } ; exit 0 }
}]
  if {$body eq {}} {
    set body {
set v {} ; catch {set v [xschem get version]} v
set c {} ; catch {set c [xschem get build_commit]} c
rep "version $v"
rep "commit $c"
xschem wire 100 100 200 100
set lf [xschem get actionlog_filename]
set f [open $lf r] ; set t [read $f] ; close $f
if {[string first {xschem wire 100 100 200 100} $t] < 0} { xschem log_action {xschem wire 100 100 200 100} }
rep "wires [xschem get wires]"
leave
}
  }
  wfile [file join $dir child.tcl] "$pre\n$body"
  set path $::env(PATH) ; if {$pathpre ne {}} { set path $pathpre:$path }
  set words [list $prog {*}$first --nogui --pipe -q --logdir [file join $dir logdir] --script [file join $dir child.tcl]]
  set ::launched($tag) $words
  set cmd [list exec timeout 90 env XSCHEM_SHAREDIR=$::SHARE PATH=$path sh -c {cd "$1" && shift && exec "$@"} sh $cwd]
  lappend cmd {*}$words >& [file join $dir out.txt] < /dev/null
  set st 0
  if {[catch {uplevel #0 $cmd}]} { set st [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : -1}] }
  set rep {} ; catch {set rep [split [string trim [rbin [file join $dir report.txt]]] \n]}
  return [list $st $rep]
}
# what the version option prints, by the words <prog>: {the version's line, the line after it}
proc version_lines {prog} {
  catch {exec timeout 90 env XSCHEM_SHAREDIR=$::SHARE $prog --version < /dev/null 2>@1} out
  set l [split $out \n]
  set k [lsearch -glob $l {XSCHEM V*}]
  if {$k < 0} { return [list {no version line} {}] }
  return [list [lindex $l $k] [lindex $l [expr {$k + 1}]]]
}
# the real file under another name in a folder of this suite: a second name of the same
# file where the folders are on one disk, a copy elsewhere
proc second_name {p} {
  file mkdir [file dirname $p]
  if {[catch {file link -hard $p $::REAL}]} { file copy $::REAL $p }
  return $p
}
# build_commit.sh run in <folder>, with <envwords> before it: the one line it prints
proc commit_word {folder script {envwords {}}} {
  if {[catch {exec timeout 60 env {*}$envwords sh -c {cd "$1" && exec sh "$2"} sh $folder $script 2>/dev/null} out]} { return "error: $out" }
  return $out
}

if {[catch {
  # ---- H: the head of a fresh log -------------------------------------------------------
  set cwdH [file join $SCRATCH cwdH] ; file mkdir $cwdH
  set rH [child h $cwdH $XS]
  set L [loglines h]
  set ver {} ; set word {}
  foreach l [lindex $rH 1] {
    if {[string match {version *} $l]} { set ver [string range $l 8 end] }
    if {[string match {commit *} $l]} { set word [string range $l 7 end] }
  }
  check "R2391-H1 the head of a fresh log: the title, the launch line, the folder, the executable, the version, in this order (the second xschem's end; each line's first word)" \
    [list [lindex $rH 0] [lmap l [lrange $L 0 4] {lindex [split $l :] 0}]] \
    [list 0 [list {# xschem action log} {# launch} {# cwd} {# executable} {# version}]]
  check "R2391-H2 the first three lines are as they were: the title, the command as it was typed, the folder" \
    [lrange $L 0 2] [list {# xschem action log} "# launch: [launch_words $::launched(h)]" "# cwd: $cwdH"]
  check "R2391-H3 the two new lines are each one comment: the head given to a fresh interpreter runs nothing and the command after it runs (the lines that begin with #, of the first five; the command after ran; a name set)" \
    [list [llength [lsearch -all -glob [lrange $L 0 4] {#*}]] {*}[as_comment [join [lrange $L 0 4] \n]]] [list 5 1 0]
  check "R2391-H4 the executable line names the real file this suite's xschem runs from" \
    [lindex $L 3] "# executable: $REAL"

  # ---- P: the real file, however the program was started ----------------------------------
  set lnk [file join $SCRATCH lnk xs2391link] ; file mkdir [file dirname $lnk]
  file link -symbolic $lnk $REAL
  set r [child p1 $cwdH $lnk]
  check "R2391-P1 started through a symbolic link: the real file, not the link (the end; the launch line names the link; the executable line)" \
    [list [lindex $r 0] [string match "# launch: $lnk *" [lindex [loglines p1] 1]] [lindex [loglines p1] 3]] \
    [list 0 1 "# executable: $REAL"]
  set bin [file join $SCRATCH bin] ; file mkdir $bin
  file link -symbolic [file join $bin xs2391bare] $REAL
  set r [child p2 $cwdH xs2391bare $bin]
  check "R2391-P2 started by a bare name found on a PATH of this row's own: the real file (the end; the launch line names the bare name; the executable line)" \
    [list [lindex $r 0] [string match {# launch: xs2391bare *} [lindex [loglines p2] 1]] [lindex [loglines p2] 3]] \
    [list 0 1 "# executable: $REAL"]
  set cwdR [file join $SCRATCH rel deep] ; file mkdir $cwdR
  set relp "[string repeat ../ [expr {[llength [file split $cwdR]] - 1}]][string range $REAL 1 end]"
  set r [child p3 $cwdR $relp]
  check "R2391-P3 started by a relative path: the real file (the end; the launch line begins with ../; the executable line)" \
    [list [lindex $r 0] [string match {# launch: ../*} [lindex [loglines p3] 1]] [lindex [loglines p3] 3]] \
    [list 0 1 "# executable: $REAL"]
  set odd [second_name [file join $SCRATCH "real sp\{ace" "xs bin"]]
  set r [child p4 $cwdH $odd]
  set L4 [loglines p4]
  check "R2391-P4 the real file in a folder whose name holds a space and a brace: the path whole, one comment (the end; the executable line; the head as a comment)" \
    [list [lindex $r 0] [lindex $L4 3] [as_comment [join [lrange $L4 0 4] \n]]] \
    [list 0 "# executable: $odd" {1 0}]
  set nl [second_name [file join $SCRATCH "nl\nset T_INJECTED 1 ;#" "xs\\"]]
  set r [child p5 $cwdH $nl]
  set L5 [loglines p5]
  check "R2391-P5 the real file in a folder whose name holds a line end, under a name that ends in a backslash: one line, the line end written as two characters, a space after the last backslash; nothing of it runs (the end; the executable line; the line after it; the head as a comment)" \
    [list [lindex $r 0] [lindex $L5 3] [string match {# version: *} [lindex $L5 4]] [as_comment [join [lrange $L5 0 4] \n]]] \
    [list 0 "# executable: [string map [list \n {\n}] $nl] " 1 {1 0}]

  # ---- F: the folder's line ----------------------------------------------------------------
  # the name's second line is a command that would leave a file in the folder a log is given
  # again in, and set a name
  set cwdF [file join $SCRATCH "cw\nclose \[open MARK2391 w\] ; set T_INJECTED 1 ;#"] ; file mkdir $cwdF
  set r [child f1 $cwdF $XS]
  set LF [loglines f1]
  check "R2391-F1 started in a folder whose name holds a line end and a command after it: the folder's line is one line, the line end written as two characters, and the executable's line follows it; the head runs nothing (the end; the third line; the fourth line's first word; the head as a comment)" \
    [list [lindex $r 0] [lindex $LF 2] [lindex [split [lindex $LF 3] :] 0] [as_comment [join [lrange $LF 0 4] \n]]] \
    [list 0 "# cwd: [string map [list \n {\n}] $cwdF]" {# executable} {1 0}]
  # the same with a carriage return: for `eval` it is no line end, for the `source` of the
  # door it is one, so this row's proof is the log given again (row F3, among the R rows)
  set cwdC [file join $SCRATCH "cr\rclose \[open MARKCR2391 w\] ; set T_INJECTED 1 ;#"] ; file mkdir $cwdC
  set rC [child f3 $cwdC $XS]
  set LC [split [string trimright [rbin [logfile f3]] \n] \n]

  # ---- X: the byte at which `source` ends a file ------------------------------------------------
  set zreal [second_name [file join $SCRATCH "cz${SUB}b" xs]]
  set zlnk [file join $SCRATCH lnk xs2391z] ; file link -symbolic $zlnk $zreal
  set rX1 [child x1 $cwdH $zlnk]
  set cwdZ [file join $SCRATCH "wz${SUB}b"] ; file mkdir $cwdZ
  set rX2 [child x2 $cwdZ $XS]
  set rX3 [child x3 $cwdH $zreal]

  # ---- V: the version and the commit, in three places ---------------------------------------
  set vl [version_lines $XS]
  check "R2391-V1 the version line of the log holds what a script reads: `xschem get version` and `xschem get build_commit` (the line; neither answer is empty)" \
    [list [lindex $L 4] [expr {$ver ne {} && $word ne {}}]] [list "# version: $ver commit $word" 1]
  check "R2391-V2 the version option prints the same: its first line as it was, the commit on the line after it" \
    $vl [list "XSCHEM V$ver" "Built from commit $word"]
  check "R2391-V3 the word of the commit is one word of letters, digits and . _ + - , no longer than 40 (it is in a comment of the log and in a C string)" \
    [regexp {^[A-Za-z0-9._+-]{1,40}$} $word] 1
  # a question for the version is no session: with --logdir beside it (a folder that is
  # there; a folder that is not) no log is opened and no folder is made
  set vdir [file join $SCRATCH vlog] ; file mkdir $vdir
  set vs {}
  foreach {d words} [list \
      $vdir [list --version --logdir $vdir] \
      [file join $SCRATCH vlog2] [list -v --logdir [file join $SCRATCH vlog2]] \
      [file join $SCRATCH vlog3] [list --logdir [file join $SCRATCH vlog3] --version] \
      [file join $SCRATCH vlog4] [list -qv --logdir [file join $SCRATCH vlog4]] \
      [file join $SCRATCH vlog5] [list --version --nolog --logdir [file join $SCRATCH vlog5]]] {
    set st [catch {exec timeout 90 env XSCHEM_SHAREDIR=$::SHARE $XS {*}$words < /dev/null 2>@1} out]
    lappend vs [list $st [expr {[lsearch -glob [split $out \n] {XSCHEM V*}] >= 0}] [file exists $d] [llength [glob -nocomplain -directory $d *]] \
      [string match {*mutually exclusive*} $out]]
  }
  check "R2391-V4 the version option alone with --logdir beside it answers and opens no log: by --version with a folder that is there; by -v with a folder that is not; with --logdir before it; by -qv; and with --nolog beside --logdir it ends as it did, saying that the two exclude each other (each: the end; the version's line printed; the folder there; the files in it; those words said)" \
    $vs [list {0 1 1 0 0} {0 1 0 0 0} {0 1 0 0 0} {0 1 0 0 0} {1 1 0 0 1}]
  # the version option does not end the program where it is read: with something to run after
  # it, it is a session like any other and its log is written
  set rV [child v5 $cwdH $XS {} {} {} {-v}]
  set LV [loglines v5]
  set vcd [file join $SCRATCH vcmd] ; file mkdir [file join $vcd tmp] ; lappend ::children vcmd
  set vcmd "set ::XSCHEM_TMP_DIR {[file join $vcd tmp]} ; set no_recent_files 1 ; set ::autosave_backup 0 ; xschem wire 100 100 200 100 ; xschem log_action {xschem wire 100 100 200 100} ; catch {xschem set_modify 0}"
  set stc [catch {exec timeout 90 env XSCHEM_SHAREDIR=$::SHARE sh -c {cd "$1" && shift && exec "$@"} sh $cwdH $XS -v --logdir [file join $vcd logdir] --command $vcmd < /dev/null 2>@1}]
  set LV2 {} ; foreach f [glob -nocomplain -directory [file join $vcd logdir] *] { set LV2 [split [string trimright [rbin $f] \n] \n] }
  check "R2391-V5 the version option with something to run after it is a session like any other and its log is written: with a script that draws (-v before the other words of a second xschem), with a command (-v --logdir <a new folder> --command <the same>) (each: the end; the log's first line; the session's line is in the log)" \
    [list [list [lindex $rV 0] [lindex $LV 0] [expr {[lsearch -exact $LV {xschem wire 100 100 200 100}] >= 0}]] \
          [list $stc [lindex $LV2 0] [expr {[lsearch -exact $LV2 {xschem wire 100 100 200 100}] >= 0}]]] \
    [list [list 0 {# xschem action log} 1] [list 0 {# xschem action log} 1]]

  # ---- S: the word build_commit.sh prints ---------------------------------------------------
  set SH [file join $repo src build_commit.sh]
  set GIT [lindex [auto_execok git] 0]
  set srcdir [file join $repo src]
  set h {} ; set tracked 0
  if {$GIT ne {}} {
    catch {set h [exec timeout 60 $GIT -C $srcdir rev-parse --short HEAD 2>/dev/null]}
    set tracked [expr {![catch {exec timeout 60 $GIT -C $srcdir ls-files --error-unmatch xschem.h 2>/dev/null}]}]
  }
  set w1 [commit_word $srcdir $SH {XSCHEM_COMMIT=}]
  if {$h ne {} && $tracked} {
    check "R2391-S1 in this tree, a git checkout: the abbreviated commit git names, with the mark or without (the form; the word without its mark is git's)" \
      [list [word_form $w1] [expr {[string trimright $w1 +] eq $h}] [expr {$w1 ne {unknown}}]] [list 1 1 1]
  } else {
    check "R2391-S1 in this tree, which is no git checkout or has no git: the word unknown" $w1 unknown
  }
  set nogit [file join $SCRATCH nogit] ; file mkdir $nogit
  check "R2391-S2 in a folder that holds no tracked source: unknown" [commit_word $nogit $SH {XSCHEM_COMMIT=}] unknown
  set tools [file join $SCRATCH tools] ; file mkdir $tools
  set have 1
  foreach t {sh tr cut env} {
    set p [lindex [auto_execok $t] 0]
    if {$p eq {}} { set have 0 } else { file link -symbolic [file join $tools $t] $p }
  }
  if {$have} {
    check "R2391-S3 with no git on the PATH: unknown, and the script ends well" \
      [commit_word $srcdir $SH [list XSCHEM_COMMIT= PATH=$tools]] unknown
  } else {
    puts "skip: R2391-S3 a PATH without git could not be made (sh, tr, cut or env not found)"
  }
  check "R2391-S4 a text given from outside comes out, whatever git says; a character outside the alphabet becomes _ ; no more than 40 (three texts)" \
    [list [commit_word $srcdir $SH [list XSCHEM_COMMIT=pkg-1.2+b3]] [commit_word $srcdir $SH [list "XSCHEM_COMMIT=a b\"c/d"]] \
          [commit_word $srcdir $SH [list XSCHEM_COMMIT=[string repeat 0123456789 5]]]] \
    [list pkg-1.2+b3 a_b_c_d [string repeat 0123456789 4]]
  if {$GIT ne {}} {
    set top [file join $SCRATCH gitrepo] ; set gsrc [file join $top src] ; file mkdir $gsrc
    wfile [file join $gsrc xschem.h] "/* a header of this row's own */"
    wfile [file join $gsrc other.h] "/* a second header of this row's own */"
    wfile [file join $top README] "a paper of this row's own"
    set made [expr {![catch {
      exec timeout 60 $GIT -C $top init -q 2>@1
      exec timeout 60 $GIT -C $top add src/xschem.h src/other.h README 2>@1
      exec timeout 60 $GIT -C $top -c user.name=row -c user.email=row@example.invalid commit -q -m one 2>@1
    } giterr]}]
    if {$made} {
      set gh [exec timeout 60 $GIT -C $top rev-parse --short HEAD]
      set a [commit_word $gsrc $SH {XSCHEM_COMMIT=}]
      wfile [file join $top README] "the paper, changed"
      set b [commit_word $gsrc $SH {XSCHEM_COMMIT=}]
      wfile [file join $gsrc new.c] "/* not tracked */"
      set c [commit_word $gsrc $SH {XSCHEM_COMMIT=}]
      check "R2391-S5 a checkout of this row's own: the abbreviated commit with no mark where nothing changed, where a tracked file OUTSIDE the folder changed, where a file that is not tracked was added (the three words; the form)" \
        [list $a $b $c [word_form $a]] [list $gh $gh $gh 1]
      wfile [file join $gsrc xschem.h] "/* the header, changed */"
      check "R2391-S6 the same checkout with a tracked file of the folder changed: the mark after the commit" \
        [commit_word $gsrc $SH {XSCHEM_COMMIT=}] "$gh+"
      # the changed header written again as it was committed, and a second tracked file's time
      # moved: times changed and no byte did, where a git command that tidies its index
      # would write the index now
      set idx [file join $top .git index]
      wfile [file join $gsrc xschem.h] "/* a header of this row's own */"
      file mtime [file join $gsrc other.h] [expr {[file mtime [file join $gsrc other.h]] - 86400}]
      set i0 [rbin $idx]
      set w8 [commit_word $gsrc $SH {XSCHEM_COMMIT=}]
      check "R2391-S8 the script only reads the checkout: where a tracked file's time changed and its bytes did not, git's index is the same file after the script (the word; the index as it was)" \
        [list $w8 [expr {[rbin $idx] eq $i0}]] [list $gh 1]
      set lk [file join $top .git index.lock]
      wfile $lk "held by another"
      file mtime [file join $gsrc other.h] [expr {[file mtime [file join $gsrc other.h]] - 86400}]
      set i1 [rbin $idx]
      set w9 [commit_word $gsrc $SH {XSCHEM_COMMIT=}]
      check "R2391-S9 with a lock file standing in the checkout the script prints the word and the lock file stands as it stood (the word; the lock file's text; the index as it was)" \
        [list $w9 [string trim [rbin $lk]] [expr {[rbin $idx] eq $i1}]] [list $gh {held by another} 1]
      # ---- the environment of a git hook, and of a person who named a repository ----
      set other [file join $SCRATCH gitother] ; file mkdir $other
      wfile [file join $other xschem.h] "/* a header of another repository */"
      set made2 [expr {![catch {
        exec timeout 60 $GIT -C $other init -q 2>@1
        exec timeout 60 $GIT -C $other add xschem.h 2>@1
        exec timeout 60 $GIT -C $other -c user.name=row -c user.email=row@example.invalid commit -q -m other 2>@1
      }]}]
      set oh {} ; catch {set oh [exec timeout 60 $GIT -C $other rev-parse --short HEAD]}
      check "R2391-S10 the script where git's environment is set for a hook: GIT_DIR=.git and GIT_WORK_TREE=. (what a git started with --git-dir=.git --work-tree=. hands its hooks: right only at the checkout's top); GIT_DIR=.git alone; GIT_DIR naming this checkout's own git folder by its full path and no GIT_WORK_TREE (as the commit hooks of a linked worktree get their own): this checkout's commit each time, not unknown" \
        [list [commit_word $gsrc $SH {XSCHEM_COMMIT= GIT_DIR=.git GIT_WORK_TREE=.}] [commit_word $gsrc $SH {XSCHEM_COMMIT= GIT_DIR=.git}] \
              [commit_word $gsrc $SH [list XSCHEM_COMMIT= GIT_DIR=[file join $top .git]]]] [list $gh $gh $gh]
      check "R2391-S11 with GIT_DIR naming ANOTHER repository, one that tracks a file xschem.h at its top: this checkout's commit, not the other's (the other was made; the two commits differ; the word)" \
        [list $made2 [expr {$oh ne {} && $oh ne $gh}] [commit_word $gsrc $SH [list XSCHEM_COMMIT= GIT_DIR=[file join $other .git]]]] [list 1 1 $gh]
      check "R2391-S12 with GIT_DIR and GIT_WORK_TREE both naming this checkout: its commit" \
        [commit_word $gsrc $SH [list XSCHEM_COMMIT= GIT_DIR=[file join $top .git] GIT_WORK_TREE=$top]] $gh
      # a folder that no checkout tracks: the environment is all that says which repository it
      # belongs to, so git is asked with it as it was given
      set apart [file join $SCRATCH apart] ; file mkdir $apart
      wfile [file join $apart xschem.h] "/* a header of another repository */"
      check "R2391-S13 a folder that no checkout tracks, with GIT_DIR naming a repository: that repository's commit where it tracks the folder's xschem.h, unknown where it does not" \
        [list [commit_word $apart $SH [list XSCHEM_COMMIT= GIT_DIR=[file join $other .git]]] [commit_word $apart $SH [list XSCHEM_COMMIT= GIT_DIR=[file join $top .git]]]] [list $oh unknown]
      check "R2391-S15 with GIT_WORK_TREE naming another folder, and with GIT_INDEX_FILE naming another repository's index: this checkout's commit both times (the two names are dropped for the first question, as GIT_DIR is)" \
        [list [commit_word $gsrc $SH [list XSCHEM_COMMIT= GIT_WORK_TREE=$apart]] [commit_word $gsrc $SH [list XSCHEM_COMMIT= GIT_INDEX_FILE=[file join $other .git index]]]] [list $gh $gh]
      # the abbreviation's length is git's: the row's checkout asks for five
      catch {exec timeout 60 $GIT -C $top config core.abbrev 5 2>@1}
      set g5 {} ; catch {set g5 [exec timeout 60 $GIT -C $top rev-parse --short HEAD]}
      set w5 [commit_word $gsrc $SH {XSCHEM_COMMIT=}]
      check "R2391-S14 the abbreviation's length is git's own: with core.abbrev 5 in the checkout the word is git's five characters (the length of git's own word; the script's word; its form)" \
        [list [string length $g5] $w5 [word_form $w5]] [list 5 $g5 1]
    } else {
      puts "skip: R2391-S5 R2391-S6 R2391-S8 R2391-S9 R2391-S10 R2391-S11 R2391-S12 R2391-S13 R2391-S14 R2391-S15 a checkout of this row's own could not be made ($giterr)"
    }
  } else {
    puts "skip: R2391-S5 R2391-S6 R2391-S8 R2391-S9 R2391-S10 R2391-S11 R2391-S12 R2391-S13 R2391-S14 R2391-S15 no git on the PATH"
  }
  check "R2391-S7 the script is one that the build can run: it is there and ends with status 0 where it is given nothing (the file; the status)" \
    [list [file exists $SH] [catch {exec timeout 60 sh -c {cd "$1" && sh "$2" >/dev/null} sh $nogit $SH}]] [list 1 0]

  # ---- B: the rule of src/Makefile with a text given from outside ---------------------------
  set MK [file join $repo src Makefile] ; set MC [file join $repo Makefile.conf]
  set MAKE [lindex [auto_execok make] 0]
  set why {}
  if {![file exists $MK] || ![file exists $MC]} { set why "this tree holds no src/Makefile or no Makefile.conf (it was not configured)"
  } elseif {$MAKE eq {}} { set why "no make on the PATH"
  } elseif {[regexp {\s} $repo]} { set why "the tree's path holds white space" }
  if {$why ne {}} {
    puts "skip: R2391-B0 R2391-B1 R2391-B2 R2391-B3 R2391-B4 R2391-B5 R2391-B6 R2391-B7 R2391-B8 R2391-B9 R2391-B10 the rule could not be run: $why"
  } else {
    set mk [split [rbin $MK] \n]
    set k [lsearch -glob $mk {build_commit.o:*}]
    set rule {} ; set recipe {} ; set objs {} ; set shares {}
    if {$k >= 0} { set rule [lindex $mk $k] ; set recipe [lindex $mk [expr {$k + 1}]] }
    # the rule for a file of the list that is not there, and its one command
    set k2 [lsearch -exact $mk {$(SHARES):}] ; set srule {} ; set srecipe {}
    if {$k2 >= 0} { set srule [lindex $mk $k2] ; set srecipe [lindex $mk [expr {$k2 + 1}]] }
    set pre [lrange [split $rule { }] 1 end]
    # the names that are the target of a rule of the generated file (the rule for the list apart)
    set targets {}
    foreach l $mk {
      if {[regexp {^([^\t#:=]+):([^=]|$)} $l -> t]} { foreach x [split [string trim $t]] { if {$x ne {} && $x ne {$(SHARES)}} { lappend targets $x } } }
    }
    foreach l $mk { if {[regexp {^OBJ = (.*)$} $l -> o]} { foreach x $o { lappend objs [file join $repo src $x] } } }
    foreach l $mk { if {[regexp {^SHARES = (.*)$} $l -> o]} { set shares $o } }
    set missing 0 ; foreach x $objs { if {![file exists $x]} { incr missing } }
    check "R2391-B0 src/Makefile holds the rule: build_commit.o is made after the program's objects, after the script and after the run-time files of the install list, by a command that asks build_commit.sh (the rule is there; its command names the script; the link names the object; the rule names, each as a word of its own: the list of objects, the script, the list of run-time files; that list holds xschem.tcl and every file of it is there; the names of that list that are the target of another rule; the rule for a file of the list that is not there has one command, silent, that names its file and the cure; the install rule follows it)" \
      [list [expr {$k >= 0}] [expr {[string first {build_commit.sh} $recipe] >= 0 && [string index $recipe 0] eq "\t"}] \
            [expr {[lsearch -regexp $mk {^\t\$\(CC\) -o xschem \$\(OBJ\) build_commit\.o }] >= 0}] \
            [expr {[lsearch -exact $pre {$(OBJ)}] >= 0}] [expr {[lsearch -exact $pre build_commit.sh] >= 0}] \
            [expr {[lsearch -exact $pre {$(SHARES)}] >= 0}] \
            [expr {[lsearch -exact $shares xschem.tcl] >= 0}] \
            [llength [lmap x $shares {expr {[file exists [file join $repo src $x]] ? [continue] : $x}}]] \
            [lmap x $shares {expr {[lsearch -exact $targets $x] >= 0 ? $x : [continue]}}] \
            [regexp {^\t@.*\$@.*\./configure} $srecipe] [expr {$k2 >= 0 && [lsearch -glob [lrange $mk $k2 end] {install:*}] >= 0}]] \
      [list 1 1 1 1 1 1 1 0 {} 1 1]
    if {$k < 0 || ![llength $objs] || $missing} {
      puts "skip: R2391-B1 R2391-B2 R2391-B3 R2391-B4 R2391-B5 R2391-B6 R2391-B7 R2391-B8 R2391-B9 R2391-B10 no rule to run, or the tree's objects are not there ([llength $objs] named, $missing missing)"
    } else {
      set given given.text-1
      set built {}
      foreach n {1 2} {
        set bd [file join $SCRATCH build$n] ; file mkdir $bd
        file copy [file join $repo src build_commit.c] [file join $repo src build_commit.sh] $bd
        # the tree's own rule, word for word, over the tree's own objects and its own run-time
        # files; a file the rule names by itself (one that a rule of src/Makefile makes) is a
        # copy in this folder
        set sh {} ; foreach x $shares { lappend sh [file join $repo src $x] }
        foreach x $pre {
          if {![string match {$(*} $x] && $x ne {} && ![file exists [file join $bd $x]] && [file exists [file join $repo src $x]]} { file copy [file join $repo src $x] $bd }
        }
        set mini "include $MC\nOBJ = [join $objs { }]\nSHARES = [join $sh { }]\n$rule\n$recipe\n"
        append mini "xschem_given: \$(OBJ) build_commit.o\n\t\$(CC) -o xschem_given \$(OBJ) build_commit.o \$(LDFLAGS)\n"
        wfile [file join $bd mini.mk] $mini
        # the first build takes the text from the make command line, the second from the environment
        if {$n == 1} { set c [list exec timeout 600 env -u XSCHEM_COMMIT $MAKE -C $bd -f mini.mk XSCHEM_COMMIT=$given xschem_given]
        } else { set c [list exec timeout 600 env XSCHEM_COMMIT=$given $MAKE -C $bd -f mini.mk xschem_given] }
        lappend built [catch {uplevel #0 [concat $c [list >& [file join $bd make.txt]]]}]
      }
      set b1 [file join $SCRATCH build1] ; set b2 [file join $SCRATCH build2]
      set same {}
      foreach f {build_commit.o xschem_given} {
        lappend same [expr {[file exists [file join $b1 $f]] && [file exists [file join $b2 $f]] && [rbin [file join $b1 $f]] eq [rbin [file join $b2 $f]]}]
      }
      check "R2391-B1 the rule run twice with the same text given (on the make command line; in the environment): both builds end well" $built [list 0 0]
      check "R2391-B2 the two builds are the same byte for byte: the object, the linked program" $same [list 1 1]
      check "R2391-B6 the rule runs nothing where everything is built: asked right after the build whether anything is to be made, make answers no (the status of make -q)" \
        [status_of [list exec timeout 600 env -u XSCHEM_COMMIT $MAKE -q -C $b1 -f mini.mk xschem_given >& /dev/null]] 0

      # ---- a small build of the rows' own: the tree's rule word for word over two objects and
      # two run-time files of this folder. Every time is SET (whole seconds in the past), so no
      # row waits for a clock: the things built are stepped back before each change, the
      # changed file gets a time after them, and the make that follows writes at the clock's now.
      set qb [file join $SCRATCH qb] ; file mkdir $qb
      file copy [file join $repo src build_commit.c] [file join $repo src build_commit.sh] $qb
      foreach x $pre {
        if {![string match {$(*} $x] && $x ne {} && ![file exists [file join $qb $x]] && [file exists [file join $repo src $x]]} { file copy [file join $repo src $x] $qb }
      }
      wfile [file join $qb a.c] "extern const char *xschem_build_commit(void);\nint main(void) { return xschem_build_commit()\[0\] ? 0 : 1; }"
      wfile [file join $qb b.c] "int own_2391(void) { return 0; }"
      wfile [file join $qb r1.tcl] "# a run-time file of this row's own"
      wfile [file join $qb r2.tcl] "# a second run-time file of this row's own"
      set q "include $MC\nOBJ = a.o b.o\nSHARES = r1.tcl r2.tcl\n$rule\n$recipe\n"
      if {$srule ne {}} { append q "$srule\n$srecipe\n" }
      append q "prog_q: \$(OBJ) build_commit.o\n\t\$(CC) -o prog_q \$(OBJ) build_commit.o\n"
      append q "a.o: a.c\n\t\$(CC) -c -o a.o a.c\nb.o: b.c\n\t\$(CC) -c -o b.o b.c\n"
      wfile [file join $qb q.mk] $q
      set T0 [clock seconds]
      foreach f [glob -directory $qb *] { file mtime $f [expr {$T0 - 1000}] }
      proc qtime {back args} { foreach f $args { file mtime [file join $::qb $f] [expr {$::T0 - $back}] } }
      # is anything to be made: the status of make -q (0 no, 1 yes, 2 make cannot)
      proc qask {} { return [status_of [list exec timeout 60 env -u XSCHEM_COMMIT $::MAKE -q -C $::qb -f q.mk prog_q >& /dev/null]] }
      # one make: {its status, the compiles of build_commit.c, the other compiles, the links, the lines that name the cure}
      proc qmake {} {
        set o [file join $::qb make.txt]
        set st [status_of [list exec timeout 300 env XSCHEM_COMMIT=$::given $::MAKE -C $::qb -f q.mk prog_q >& $o]]
        set l {} ; catch {set l [split [rbin $o] \n]}
        set ::qlines $l
        return [list $st [llength [lsearch -all -glob $l {* -o build_commit.o build_commit.c*}]] \
          [llength [lsearch -all -regexp $l { -o [ab]\.o }]] [llength [lsearch -all -glob $l {* -o prog_q *}]] \
          [llength [lsearch -all -glob $l {*./configure*}]]]
      }
      set m0 [qmake] ; set a0 [qask]
      qtime 900 a.o b.o build_commit.o prog_q ; set a1 [qask]
      wfile [file join $qb r1.tcl] "# the run-time file, changed" ; qtime 800 r1.tcl ; set a2 [qask]
      set m1 [qmake] ; set a3 [qask]
      check "R2391-B7 a run-time file of the install list changed: make has something to do, compiles build_commit.c alone and links, and then has nothing to do (the first build: its end, one compile of build_commit.c, two others, one link, no line about a missing file; make -q after it; after the built things were stepped back; after the change; the make; make -q after it)" \
        [list $m0 $a0 $a1 $a2 $m1 $a3] [list {0 1 2 1 0} 0 0 1 {0 1 0 1 0} 0]
      qtime 700 build_commit.o prog_q ; set a1 [qask]
      qtime 600 b.o ; set a2 [qask]
      set m1 [qmake] ; set a3 [qask]
      qtime 500 build_commit.o prog_q ; set a4 [qask]
      qtime 400 build_commit.sh ; set a5 [qask]
      set m2 [qmake] ; set a6 [qask]
      check "R2391-B9 an object of the program written again, and then the script: each time make has something to do, compiles build_commit.c alone and links, and then has nothing to do (make -q before; after the object's time moved; the make; make -q after; before; after the script's time moved; the make; make -q after)" \
        [list $a1 $a2 $m1 $a3 $a4 $a5 $m2 $a6] [list 0 1 {0 1 0 1 0} 0 0 1 {0 1 0 1 0} 0]
      qtime 300 build_commit.o prog_q ; set a1 [qask]
      file delete [file join $qb r2.tcl] ; set a2 [qask]
      set m1 [qmake] ; set said [lsearch -all -inline -glob $::qlines {*./configure*}]
      set a3 [qask]
      set inobj [expr {[string first $given [rbin [file join $qb build_commit.o]]] >= 0}]
      wfile [file join $qb r2.tcl] "# the second run-time file, back" ; qtime 1000 r2.tcl
      set m2 [qmake] ; set a4 [qask]
      check "R2391-B8 a run-time file of the install list that is not there does not stop the build: one line names the file and the cure, the word is made, and make goes on asking for a make until the file is back (make -q before; with the file gone; the make: its end, one compile, no other, one link, ONE line; that line names the file; the word is in the object; make -q after it; the file back: the make says no such line; make -q after it)" \
        [list $a1 $a2 $m1 [expr {[llength $said] == 1 && [string match {*r2.tcl*} [lindex $said 0]]}] $inobj $a3 [lindex $m2 4] $a4] \
        [list 0 1 {0 1 0 1 1} 1 1 1 0 0]
      # a make told to make everything again runs the rule's command for every file of the list
      proc qmakeB {} {
        set o [file join $::qb makeB.txt]
        set st [status_of [list exec timeout 300 env XSCHEM_COMMIT=$::given $::MAKE -B -C $::qb -f q.mk prog_q >& $o]]
        set l {} ; catch {set l [split [rbin $o] \n]}
        return [list $st [llength [lsearch -all -glob $l {*is not there*}]] [llength [lsearch -all -glob $l {*r2.tcl*is not there*}]]]
      }
      set mB1 [qmakeB]
      file delete [file join $qb r2.tcl] ; set mB2 [qmakeB]
      check "R2391-B10 a make told to make everything again (make -B) runs that rule for every file of the list: it says of no file that is there that it is not, and says its one line for a file that is gone (with every file there: the end, the lines that say a file is not there, those of them that name the second file; with the second file gone: the same three)" \
        [list $mB1 $mB2] [list {0 0 0} {0 1 1}]
      set xg [file join $b1 xschem_given]
      set rg [child bg $cwdH $xg]
      set LG [loglines bg]
      set gword {}
      foreach l [lindex $rg 1] { if {[string match {commit *} $l]} { set gword [string range $l 7 end] } }
      check "R2391-B3 the program built with the text shows it in its log's head (the end; the version line; the executable line names that program)" \
        [list [lindex $rg 0] [lindex $LG 4] [lindex $LG 3]] [list 0 "# version: $ver commit $given" "# executable: $xg"]
      check "R2391-B4 ... and a script reads it" $gword $given
      check "R2391-B5 ... and the version option prints it" [version_lines $xg] [list "XSCHEM V$ver" "Built from commit $given"]
    }
  }

  # ---- R: a log given again ------------------------------------------------------------------
  set again {
set rc [catch {replay_action_log_run $from} a]
rep "door $rc $a"
rep "wires [xschem get wires]"
rep "injected [info exists ::T_INJECTED]"
leave
}
  set sess {} ; foreach l [lindex $rH 1] { if {[string match {wires *} $l]} { set sess $l } }
  set r1 [child r1 $cwdH $XS {} $again [logfile h]]
  check "R2391-R1 the log of a session given again in a fresh xschem through the door ends where the session ended: the new lines are comments (the session's wires; the end and the report of the xschem that was given the log: the door raised nothing and answered 1, the wires, no name set)" \
    [list $sess $r1] [list {wires 1} [list 0 [list {door 0 1} {wires 1} {injected 0}]]]
  set r2 [child r2 $cwdH $XS {} $again [logfile p5]]
  check "R2391-R2 the log of the program in the folder with a line end in its name, given again: the same end, and nothing of the folder's name ran" \
    $r2 [list 0 [list {door 0 1} {wires 1} {injected 0}]]
  set cwdG [file join $SCRATCH cwdG] ; file mkdir $cwdG
  set r3 [child f2 $cwdG $XS {} $again [logfile f1]]
  check "R2391-F2 the log of the xschem started in the folder with a line end and a command in its name, given again in a fresh xschem: the same end, no name set, and no file made where it was given (the end and the report; the files of that folder)" \
    [list $r3 [glob -nocomplain -tails -directory $cwdG *]] [list [list 0 [list {door 0 1} {wires 1} {injected 0}]] {}]
  set cwdG3 [file join $SCRATCH cwdG3] ; file mkdir $cwdG3
  set r4 [child f3again $cwdG3 $XS {} $again [logfile f3]]
  check "R2391-F3 started in a folder whose name holds a carriage return and a command after it: the folder's line is one line of the file with the carriage return written as two characters, and the log given again through the door runs the session's line and nothing of the name (the end; no carriage return in the log; the third line; the fourth line's first word; the end and the report of the xschem that was given the log; the files of the folder it was given in)" \
    [list [lindex $rC 0] [expr {[string first \r [rbin [logfile f3]]] < 0}] [lindex $LC 2] [lindex [split [lindex $LC 3] :] 0] $r4 [glob -nocomplain -tails -directory $cwdG3 *]] \
    [list 0 1 "# cwd: [string map [list \r {\r}] $cwdC]" {# executable} [list 0 [list {door 0 1} {wires 1} {injected 0}]] {}]
  # the byte that ends a `source`: each log holds none, its line holds the four characters,
  # and given again through the door the session's line runs (a log cut at the byte would
  # give `door 0 1` and no wire)
  set xr {} ; set xe {}
  foreach {tag r line want} [list \
      x1 $rX1 3 "# executable: [string map [list $SUB {\x1a}] $zreal]" \
      x2 $rX2 2 "# cwd: [string map [list $SUB {\x1a}] $cwdZ]" \
      x3 $rX3 1 "# launch: [launch_words $::launched(x3)]"] {
    set lf [logfile $tag]
    set ra [child ${tag}again $cwdH $XS {} $again $lf]
    lappend xr [list $tag [lindex $r 0] [expr {$lf ne {} && [string first $SUB [rbin $lf]] < 0}] [lindex [loglines $tag] $line] $ra]
    lappend xe [list $tag 0 1 $want [list 0 [list {door 0 1} {wires 1} {injected 0}]]]
  }
  check "R2391-X1 the real file in a folder whose name holds the byte 0x1a, started through a link of a plain name: the executable's line holds the four characters, the log holds no such byte, and given again through the door the session's line runs (the end; no such byte in the log; the line; the end and the report of the xschem that was given the log)" \
    [lindex $xr 0] [lindex $xe 0]
  check "R2391-X2 started in a folder whose name holds that byte: the same for the folder's line" [lindex $xr 1] [lindex $xe 1]
  check "R2391-X3 the program's path typed with that byte in it: the same for the launch line" [lindex $xr 2] [lindex $xe 2]

  # ---- A: Help > About XSCHEM ----------------------------------------------------------------
  if {!$GUI} {
    puts "skip: R2391-A1 Help > About XSCHEM is a window (no display)"
  } else {
    set hm .menubar.help ; set found 0
    if {[winfo exists $hm]} {
      set last [$hm index end]
      for {set k 0} {$k <= $last} {incr k} {
        if {![catch {$hm entrycget $k -label} l] && $l eq {About XSCHEM}} { $hm invoke $k ; set found 1 ; break }
      }
    }
    # the wait ends when the Close button can be seen; where it runs out the row says so
    set t0 [clock milliseconds] ; set came 1
    while {![winfo exists .about.close] || ![winfo viewable .about.close]} {
      update ; after 20
      if {[clock milliseconds] - $t0 > 8000} { set came 0 ; break }
    }
    update
    set got {} ; set under {} ; set whole {} ; set inview {} ; set edge {}
    if {[winfo exists .about.commit] && [winfo exists .about.close]} {
      set got [.about.commit cget -text]
      set sl [pack slaves .about]
      set under [expr {[lsearch -exact $sl .about.commit] == [lsearch -exact $sl .about.xschem] + 1}]
      set whole [expr {[winfo viewable .about.close] && [winfo height .about.close] >= [winfo reqheight .about.close]
                       && [winfo width .about.close] >= [winfo reqwidth .about.close]}]
      set inview [expr {[winfo rooty .about.close] >= 0 && [winfo rooty .about.close] + [winfo height .about.close] <= [winfo screenheight .]
                        && [winfo rootx .about.close] >= 0 && [winfo rootx .about.close] + [winfo width .about.close] <= [winfo screenwidth .]}]
      set edge [expr {[winfo rooty .about] + [winfo height .about] <= [winfo screenheight .]}]
    }
    catch {destroy .about} ; update
    check "R2391-A1 Help > About XSCHEM shows the commit right under the version, the word a script reads, and its Close button can be seen whole on the screen (the entry was found; the button came into view within the wait; the line; its place; the button viewable and as large as it asks to be; the button inside the screen; the dialog's lower edge on the screen)" \
      [list $found $came $got $under $whole $inview $edge] [list 1 1 "Built from commit $word" 1 1 1 1]
  }

  # ---- L: this xschem's own log --------------------------------------------------------------
  set own {} ; catch {set own [xschem get actionlog_filename]}
  if {$own eq {}} {
    puts "skip: R2391-L1 this xschem writes no session log on this arm (the row runs with --logdir)"
  } else {
    set O [lrange [split [rbin $own] \n] 0 4]
    check "R2391-L1 this xschem's own session log: the same head (each line's first word; the executable line; the version line)" \
      [list [lmap l $O {lindex [split $l :] 0}] [lindex $O 3] [lindex $O 4]] \
      [list [list {# xschem action log} {# launch} {# cwd} {# executable} {# version}] "# executable: $REAL" "# version: $ver commit $word"]
  }
} e]} { puts "FAIL: suite ABORTED -> $e : FAIL" ; puts $::errorInfo ; incr fail }

# nothing of this suite's second xschems is left: every undo folder they made was under their
# own folder, named here by child
set left {}
foreach tag $::children { foreach p [glob -nocomplain -directory [file join $::SCRATCH $tag tmp] *] { lappend left $tag/[file tail $p] } }
check "R2391-Z nothing of this suite's second xschems is left under their own folders (the folders left, by child; the count of children is not 0)" \
  [list $left [expr {[llength $::children] > 0}]] [list {} 1]

catch { xschem set_modify 0 }
if {$fail == 0} {
  puts "OVERALL: ok ($npass checks)"
  puts "RESULT: ALL PASS ($npass checks)"
} else {
  puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
