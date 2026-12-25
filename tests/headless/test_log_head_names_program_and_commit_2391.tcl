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
#   V1-V3  the version line equals what the script reads and what the version option prints;
#          the first line of the version option is as it was; the word's alphabet
#   S1-S7  the word build_commit.sh prints: in this tree; in a folder that is no checkout; with
#          no git on the PATH; given from outside; in a checkout of the row's own with nothing
#          changed, with a tracked file changed outside the folder, with a file that is not
#          tracked, with a tracked file changed in the folder (the mark)
#   S8 S9  the script only reads the checkout: git's index is the same file after it where a
#          tracked file's time changed and its bytes did not; with a lock file standing in
#          the checkout the word comes out and the lock file stands
#   B0-B7  the rule of src/Makefile, run in this suite's folder with a text given from outside:
#          the same bytes twice; the text in the log's head, in the version option, in the
#          script's answer; make finds nothing to do right after the build; a run-time file
#          of the install list changed: make has one thing to compile, and the link
#   A1     Help > About XSCHEM shows the commit under the version (the display; a `skip:`
#          where there is none)
#   R1 R2  a log given again in a fresh xschem ends where its session ended; nothing of a
#          folder's name is carried out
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
    set t [string map [list \n {\n} \r {\r}] $w]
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
# mark or without, or the word for "not known"
proc word_form {w} { return [regexp {^([0-9a-f]{7,40}\+?|unknown)$} $w] }

set XS [info nameofexecutable]
set REAL [realfile $XS]
set SHARE $::XSCHEM_SHAREDIR
set SCRATCH [realfile $scratch]

# A SECOND XSCHEM, started in <cwd> by the words <prog> as a shell starts a program (a bare
# name is looked up on the PATH, with <pathpre> before it), with no display, with a session
# log in <its folder>/logdir. It reports what a script reads, draws one wire and writes the
# wire's line, then runs <body>. Returns {status, report lines}. Every one runs under `timeout`.
set ::children {}
proc child {tag cwd prog {pathpre {}} {body {}} {from {}}} {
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
  set words [list $prog --nogui --pipe -q --logdir [file join $dir logdir] --script [file join $dir child.tcl]]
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
  if {[catch {exec env {*}$envwords sh -c {cd "$1" && exec sh "$2"} sh $folder $script 2>/dev/null} out]} { return "error: $out" }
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

  # ---- V: the version and the commit, in three places ---------------------------------------
  set vl [version_lines $XS]
  check "R2391-V1 the version line of the log holds what a script reads: `xschem get version` and `xschem get build_commit` (the line; neither answer is empty)" \
    [list [lindex $L 4] [expr {$ver ne {} && $word ne {}}]] [list "# version: $ver commit $word" 1]
  check "R2391-V2 the version option prints the same: its first line as it was, the commit on the line after it" \
    $vl [list "XSCHEM V$ver" "Built from commit $word"]
  check "R2391-V3 the word of the commit is one word of letters, digits and . _ + - , no longer than 40 (it is in a comment of the log and in a C string)" \
    [regexp {^[A-Za-z0-9._+-]{1,40}$} $word] 1

  # ---- S: the word build_commit.sh prints ---------------------------------------------------
  set SH [file join $repo src build_commit.sh]
  set GIT [lindex [auto_execok git] 0]
  set srcdir [file join $repo src]
  set h {} ; set tracked 0
  if {$GIT ne {}} {
    catch {set h [exec $GIT -C $srcdir rev-parse --short HEAD 2>/dev/null]}
    set tracked [expr {![catch {exec $GIT -C $srcdir ls-files --error-unmatch xschem.h 2>/dev/null}]}]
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
      exec $GIT -C $top init -q 2>@1
      exec $GIT -C $top add src/xschem.h src/other.h README 2>@1
      exec $GIT -C $top -c user.name=row -c user.email=row@example.invalid commit -q -m one 2>@1
    } giterr]}]
    if {$made} {
      set gh [exec $GIT -C $top rev-parse --short HEAD]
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
    } else {
      puts "skip: R2391-S5 R2391-S6 R2391-S8 R2391-S9 a checkout of this row's own could not be made ($giterr)"
    }
  } else {
    puts "skip: R2391-S5 R2391-S6 R2391-S8 R2391-S9 no git on the PATH"
  }
  check "R2391-S7 the script is one that the build can run: it is there and ends with status 0 where it is given nothing (the file; the status)" \
    [list [file exists $SH] [catch {exec sh -c {cd "$1" && sh "$2" >/dev/null} sh $nogit $SH}]] [list 1 0]

  # ---- B: the rule of src/Makefile with a text given from outside ---------------------------
  set MK [file join $repo src Makefile] ; set MC [file join $repo Makefile.conf]
  set MAKE [lindex [auto_execok make] 0]
  set why {}
  if {![file exists $MK] || ![file exists $MC]} { set why "this tree holds no src/Makefile or no Makefile.conf (it was not configured)"
  } elseif {$MAKE eq {}} { set why "no make on the PATH"
  } elseif {[regexp {\s} $repo]} { set why "the tree's path holds white space" }
  if {$why ne {}} {
    puts "skip: R2391-B0 R2391-B1 R2391-B2 R2391-B3 R2391-B4 R2391-B5 R2391-B6 R2391-B7 the rule could not be run: $why"
  } else {
    set mk [split [rbin $MK] \n]
    set k [lsearch -glob $mk {build_commit.o:*}]
    set rule {} ; set recipe {} ; set objs {} ; set shares {}
    if {$k >= 0} { set rule [lindex $mk $k] ; set recipe [lindex $mk [expr {$k + 1}]] }
    foreach l $mk { if {[regexp {^OBJ = (.*)$} $l -> o]} { foreach x $o { lappend objs [file join $repo src $x] } } }
    foreach l $mk { if {[regexp {^SHARES = (.*)$} $l -> o]} { set shares $o } }
    set missing 0 ; foreach x $objs { if {![file exists $x]} { incr missing } }
    check "R2391-B0 src/Makefile holds the rule: build_commit.o is made after the program's objects and after the run-time files of the install list, by a command that asks build_commit.sh (the rule is there; its command names the script; the link names the object; the rule names the list of run-time files; that list holds xschem.tcl and every file of it is there)" \
      [list [expr {$k >= 0}] [expr {[string first {build_commit.sh} $recipe] >= 0 && [string index $recipe 0] eq "\t"}] \
            [expr {[lsearch -regexp $mk {^\t\$\(CC\) -o xschem \$\(OBJ\) build_commit\.o }] >= 0}] \
            [expr {[string first {$(SHARES)} $rule] >= 0}] \
            [expr {[lsearch -exact $shares xschem.tcl] >= 0}] \
            [llength [lmap x $shares {expr {[file exists [file join $repo src $x]] ? [continue] : $x}}]]] [list 1 1 1 1 1 0]
    if {$k < 0 || ![llength $objs] || $missing} {
      puts "skip: R2391-B1 R2391-B2 R2391-B3 R2391-B4 R2391-B5 R2391-B6 R2391-B7 no rule to run, or the tree's objects are not there ([llength $objs] named, $missing missing)"
    } else {
      set given given.text-1
      set built {}
      foreach n {1 2} {
        set bd [file join $SCRATCH build$n] ; file mkdir $bd
        file copy [file join $repo src build_commit.c] [file join $repo src build_commit.sh] $bd
        # the tree's own rule, word for word, over the tree's own objects and its own run-time
        # files, but ONE of those, which is a copy in this folder (row B7 changes it)
        set sh {} ; set mine {}
        foreach x $shares {
          if {$mine eq {} && [file exists [file join $repo src $x]]} {
            set mine [file join $bd runtime_file_2391] ; file copy [file join $repo src $x] $mine ; lappend sh $mine
          } else { lappend sh [file join $repo src $x] }
        }
        set mini "include $MC\nOBJ = [join $objs { }]\nSHARES = [join $sh { }]\n$rule\n$recipe\n"
        append mini "xschem_given: \$(OBJ) build_commit.o\n\t\$(CC) -o xschem_given \$(OBJ) build_commit.o \$(LDFLAGS)\n"
        wfile [file join $bd mini.mk] $mini
        # the first build takes the text from the make command line, the second from the environment
        if {$n == 1} { set c [list exec env -u XSCHEM_COMMIT $MAKE -C $bd -f mini.mk XSCHEM_COMMIT=$given xschem_given]
        } else { set c [list exec env XSCHEM_COMMIT=$given $MAKE -C $bd -f mini.mk xschem_given] }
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
        [catch {exec env -u XSCHEM_COMMIT $MAKE -q -C $b1 -f mini.mk xschem_given >& /dev/null}] 0
      # a run-time file of the install list written again (the copy in the second build's folder)
      set q1 [catch {exec env -u XSCHEM_COMMIT $MAKE -q -C $b2 -f mini.mk xschem_given >& /dev/null}]
      after 50
      set rt [file join $b2 runtime_file_2391]
      if {[file exists $rt]} { wfile $rt "[rbin $rt]\n# a line more" }
      set q2 [catch {exec env -u XSCHEM_COMMIT $MAKE -q -C $b2 -f mini.mk xschem_given >& /dev/null}]
      set rm [catch {exec env XSCHEM_COMMIT=$given $MAKE -C $b2 -f mini.mk xschem_given >& [file join $b2 make2.txt]}]
      set out {} ; catch {set out [split [rbin [file join $b2 make2.txt]] \n]}
      set q3 [catch {exec env -u XSCHEM_COMMIT $MAKE -q -C $b2 -f mini.mk xschem_given >& /dev/null}]
      check "R2391-B7 a run-time file of the install list changed: make has something to do, compiles build_commit.c alone and links, and then has nothing to do (make -q before the change; after it; the make's end; the compiles; the links; make -q after the make)" \
        [list $q1 $q2 $rm [llength [lsearch -all -regexp $out { -c .* -o \S+\.o }]] [llength [lsearch -all -regexp $out { -o xschem_given }]] $q3] \
        [list 0 1 0 1 1 0]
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
rep "door $rc"
rep "wires [xschem get wires]"
rep "injected [info exists ::T_INJECTED]"
leave
}
  set sess {} ; foreach l [lindex $rH 1] { if {[string match {wires *} $l]} { set sess $l } }
  set r1 [child r1 $cwdH $XS {} $again [logfile h]]
  check "R2391-R1 the log of a session given again in a fresh xschem ends where the session ended: the new lines are comments (the session's wires; the end and the report of the xschem that was given the log)" \
    [list $sess $r1] [list {wires 1} [list 0 [list {door 0} {wires 1} {injected 0}]]]
  set r2 [child r2 $cwdH $XS {} $again [logfile p5]]
  check "R2391-R2 the log of the program in the folder with a line end in its name, given again: the same end, and nothing of the folder's name ran" \
    $r2 [list 0 [list {door 0} {wires 1} {injected 0}]]
  set cwdG [file join $SCRATCH cwdG] ; file mkdir $cwdG
  set r3 [child f2 $cwdG $XS {} $again [logfile f1]]
  check "R2391-F2 the log of the xschem started in the folder with a line end and a command in its name, given again in a fresh xschem: the same end, no name set, and no file made where it was given (the end and the report; the files of that folder)" \
    [list $r3 [glob -nocomplain -tails -directory $cwdG *]] [list [list 0 [list {door 0} {wires 1} {injected 0}]] {}]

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
    set t0 [clock milliseconds]
    while {![winfo exists .about.close] || ![winfo ismapped .about.close]} {
      update ; after 20
      if {[clock milliseconds] - $t0 > 8000} break
    }
    update
    set got {} ; set under {} ; set inview {}
    if {[winfo exists .about.commit]} {
      set got [.about.commit cget -text]
      set sl [pack slaves .about]
      set under [expr {[lsearch -exact $sl .about.commit] == [lsearch -exact $sl .about.xschem] + 1}]
      set inview [expr {[winfo rooty .about.close] >= 0 && [winfo rooty .about.close] + [winfo height .about.close] <= [winfo screenheight .]
                        && [winfo rootx .about.close] >= 0 && [winfo rootx .about.close] + [winfo width .about.close] <= [winfo screenwidth .]}]
    }
    catch {destroy .about} ; update
    check "R2391-A1 Help > About XSCHEM shows the commit right under the version, the word a script reads, and its Close button is on the screen (the entry was found; the line; its place; the button in view)" \
      [list $found $got $under $inview] [list 1 "Built from commit $word" 1 1]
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
