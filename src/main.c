/* File: main.c
 *
 * This file is part of XSCHEM,
 * a schematic capture and Spice/Vhdl/Verilog netlisting tool for circuit
 * simulation.
 * Copyright (C) 1998-2024 Stefan Frederik Schippers
 *
 * This program is free software; you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation; either version 2 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program; if not, write to the Free Software
 * Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA 02110-1301 USA
 */

#include "xschem.h"
#ifdef __unix__
#include <sys/wait.h>
#endif
#include <locale.h>
#ifdef __unix__
#include <errno.h> /* main(): a standard stream that is closed at the start */
#endif

/* THE PROCESSES THAT END WITH XSCHEM (issue 1964).
 * The simulator of a campaign's point that is under way. The Tcl side keeps the list
 * (exit_kill_add, exit_kill_forget, exit_kill_tell in xschem.tcl) and tells it here with
 * `xschem set exit_kill_pids <list>`; `xschem get exit_kill_pids` reads it back.
 *
 * NOTHING IS SIGNALLED THAT IS NOT, AT THAT MOMENT, A PROCESS THIS XSCHEM STARTED AND HAS NOT
 * YET REAPED (the second reading of the first cut: a number stayed listed after its simulator
 * had been reaped, a later unrelated process was given the same number, and `kill <xschem>`
 * killed it). Two things hold that, and either alone would:
 *  1. A number leaves the list BEFORE its process is reaped: execute_fileevent calls
 *     exit_kill_forget just before it closes the pipe, which is where Tcl reaps the process.
 *     xwin_exit() empties the list at the orderly end.
 *  2. exit_kill_now() asks waitpid(pid, WNOHANG) before it signals, and signals only on the
 *     answer 0. That answer is given only for a child of THIS process that has not ended and
 *     has not been reaped. A number xschem has reaped, and a number that belongs to a process
 *     xschem did not start, answer -1 (ECHILD). A child that has ended and is not yet reaped
 *     answers its own number and is not signalled. While a child is not reaped the system
 *     gives its number to nobody else, so a number that passes is the process that was listed.
 * waitpid() and kill() are both on POSIX's list of what a signal handler may call; nothing
 * else is called here. A status taken by this waitpid() is not missed: xschem ends on the
 * next lines of the handler. Nothing can be done after SIGKILL. */
#define EXIT_KILL_MAX 16
static volatile long exit_kill_pid[EXIT_KILL_MAX];

void exit_kill_set(const char *list)
{
  int i = 0;
  char *end;
  long v;

  while(list && *list && i < EXIT_KILL_MAX) {
    v = strtol(list, &end, 10);
    if(end == list) break;
    if(v > 1) exit_kill_pid[i++] = v; /* never 0, 1 or a negative number: those name groups */
    list = end;
  }
  for(; i < EXIT_KILL_MAX; ++i) exit_kill_pid[i] = 0;
}

/* the list as text, for a row */
const char *exit_kill_get(void)
{
  static char s[EXIT_KILL_MAX * 24 + 1];
  int i;
  size_t n;

  s[0] = '\0';
  for(i = 0; i < EXIT_KILL_MAX; ++i) {
    if(exit_kill_pid[i] > 1) {
      n = strlen(s);
      sprintf(s + n, n ? " %ld" : "%ld", (long)exit_kill_pid[i]);
    }
  }
  return s;
}

static void exit_kill_now(void)
{
  #ifdef __unix__
  int i, st;
  pid_t p;

  for(i = 0; i < EXIT_KILL_MAX; ++i) {
    p = (pid_t)exit_kill_pid[i];
    exit_kill_pid[i] = 0;
    if(p > 1 && waitpid(p, &st, WNOHANG) == 0) kill(p, SIGKILL);
  }
  #endif
}

#ifdef __unix__
/* a hang-up (the terminal xschem was started from is closed): the point's simulator is ended
 * as above, and xschem then ends as it always did at a hang-up (the default action) */
static void hup_handler(int s)
{
  exit_kill_now();
  signal(s, SIG_DFL);
  raise(s);
}
#endif

/* can not install a child handler as the tcl-tk toolkit probably already uses it */
/* #define HANDLE_SIGCHLD */

static void sig_handler(int s){
  char emergency_prefix[PATH_MAX];
  const char *emergency_dir;
  int above; /* issue 2008 */

  if(s==SIGINT) {
    fprintf(errfp, "Use 'exit' to close the program\n");
    return;
  }
  exit_kill_now(); /* issue 1964: the simulator of a campaign's point does not outlive xschem */

  /* A window that has pushed nothing yet has no undo directory (undo_dirname is NULL until
   * the first push_undo(), see init_undo() in save.c): there is nothing to keep, so no
   * emergency directory is made for it and rename() is not handed a NULL (issue 1706). */
  /* issue 2008: inside a block the step files of the sheets above wait in folders of their own
   * (Undo_park, xschem.h): they are kept too, each under its own cell's name */
  above = undo_park_emergency();
  if(xctx->undo_type == 0 && !xctx->undo_dirname) {
    if(!above)
    fprintf(errfp, "No emergency save: this window has no undo directory, nothing was pushed in it\n");
  } else if(xctx->undo_type == 0 ) { /* on disk undo */
    my_snprintf(emergency_prefix, S(emergency_prefix), "xschem_emergencysave_%s_",
             get_cell(xctx->sch[xctx->currsch], 0));
    if( !(emergency_dir = create_tmpdir(emergency_prefix)) ) {
      fprintf(errfp, "xinit(): problems creating emergency save dir\n");
      tcleval("exit 1");
    }

    if(rename(xctx->undo_dirname, emergency_dir)) {
      fprintf(errfp, "rename dir %s to %s failed\n", xctx->undo_dirname, emergency_dir);
    }
    fprintf(errfp, "EMERGENCY SAVE DIR: %s\n", emergency_dir);
  }




  fprintf(errfp, "\nFATAL: signal %d\n", s);
  fprintf(errfp, "while editing: %s\n", get_cell(xctx->sch[xctx->currsch], 0));
  exit(EXIT_FAILURE);
}

#ifdef HANDLE_SIGCHLD
static void child_handler(int signum)
{
  fprintf(errfp, "SIGCHLD received\n");
  #ifdef __unix__
  wait(NULL);
  #endif
}
#endif

int main(int argc, char **argv)
{
  int i;
  FILE *retval = 0;
  #ifdef __unix__
  int stdin_is_a_fifo = 0;
  struct stat statbuf;
  #endif
  #ifdef __unix__
  /* issue 2238: a start whose standard input, output or error is CLOSED (`<&-`, `>&-`, `2>&-`
   * in a recipe or a wrapper script). The first file xschem opens (the session log) took the
   * closed stream's number: a line meant for the standard error was written into the log as
   * a command, and the log lost its lines when main() below handled the streams. Before
   * anything opens a file, each of the three that is closed is opened on /dev/null, which
   * says nothing, as a closed stream does (the lowest free descriptor is that number) */
  for(i = 0; i <= 2; ++i) {
    if(fcntl(i, F_GETFD) == -1 && errno == EBADF) {
      int got = open("/dev/null", i ? O_WRONLY : O_RDONLY);
      if(got >= 0 && got != i) close(got);
    }
  }
  #endif
  signal(SIGINT, sig_handler);
  signal(SIGSEGV, sig_handler);
  signal(SIGILL, sig_handler);
  signal(SIGTERM, sig_handler);
  signal(SIGFPE, sig_handler);
  #ifdef __unix__
  /* issue 1964: see hup_handler(). Not where a hang-up is ignored (xschem started with nohup) */
  if(signal(SIGHUP, hup_handler) == SIG_IGN) signal(SIGHUP, SIG_IGN);
  #endif

  #ifdef HANDLE_SIGCHLD
  signal(SIGCHLD, child_handler); /* avoid zombies 20180925 --> conflicts with tcl exec */
  #endif

  errfp=stderr;
  /* 20181013 check for empty or non existing DISPLAY *before* calling Tk_Main or Tcl_Main */
#ifdef __unix__
  has_x = xserver_ok();
#endif
  cli_argc = argc;
  /* snapshot the launch line BEFORE process_options: it permutes/mutates argv in place
   * (flag slots compacted over, --opt=val NUL-split), so a later dump would lie */
  snapshot_launch_line(argc, argv);
  cli_opt_argc = process_options(argc, argv);
  /* open the action log (cwd or --logdir) while cwd and stderr are still intact
   * and before any detach redirects stderr (so a fatal logdir error is seen) */
  init_action_log();
  #ifdef __unix__
  /* if invoked in background (and not invoked from a command pipeline) detach from console */
  if(!fstat(0, &statbuf)) {
     setvbuf(stdout, NULL, _IOLBF, 0); /* set to line buffer mode */
     if(statbuf.st_mode & S_IFIFO) stdin_is_a_fifo = 1; /* input coming from a command pipe */
  }

  if(!stdin_is_a_fifo && getpgrp() != tcgetpgrp(STDOUT_FILENO) && !cli_opt_no_readline) {
    cli_opt_detach = 1;
  }
  #endif

  my_strdup(_ALLOC_ID_, &xschem_executable, argv[0]);
  if(debug_var>=1 && !has_x)
    fprintf(errfp, "main(): no DISPLAY set, assuming no X available\n");
  /* if cli_opt_detach is 1 no interactive command shell is created ...
   * using cli_opt_detach if no windowing exists (has_x == 0) is non sense so do nothing
   */

  cli_opt_argv = my_malloc(_ALLOC_ID_, cli_opt_argc * sizeof(char *));
  for(i = 0; i < cli_opt_argc; ++i) {
    cli_opt_argv[i] = NULL;
    my_strdup(_ALLOC_ID_, &cli_opt_argv[i], argv[i]);
  }


  if(cli_opt_detach) {
    #ifdef __unix__
    /* issue 2190: a start line with a print keeps where the standard error went, for the
     * print's own lines (start_line_stderr(), xinit.c): a makefile gets the sentence of a
     * print that wrote nothing */
    /* issue 2238: also for a start line with -q or -n, for the one line of a sheet that is
     * not there (closed again after the load where no print is asked: Tcl_AppInit()) */
    /* The kept descriptor is never 0, 1 or 2: a plain dup() took the number of a standard
     * input or output that the start had CLOSED (`<&-`, `>&-`), and the close of it later
     * closed xschem's own descriptor 0 or 1 (an empty netlist with exit 0; an abort with a
     * display). Where the standard error itself was closed, the top of main() has opened
     * /dev/null there: what is kept is a copy of that, and nothing is said.
     * The kept descriptor is xschem's own (close-on-exec): a program started meanwhile (by an
     * rc file, by --tcl) does not inherit it, or it would keep a makefile's log open after
     * xschem ended */
    if(cli_opt_do_print || cli_opt_quit || cli_opt_do_netlist) {
      #ifdef F_DUPFD_CLOEXEC
      cli_opt_print_stderr = fcntl(STDERR_FILENO, F_DUPFD_CLOEXEC, 3);
      #else
      cli_opt_print_stderr = fcntl(STDERR_FILENO, F_DUPFD, 3);
      if(cli_opt_print_stderr >= 0) fcntl(cli_opt_print_stderr, F_SETFD, FD_CLOEXEC);
      #endif
    }
    #endif
    fclose(stdin);
    #ifdef __unix__
    retval = freopen("/dev/null", "w", stdout);
    if(!retval) fprintf(stderr, "main(): freopen stdout to /dev/null failed\n");
    retval = freopen("/dev/null", "w", stderr);
    if(!retval) fprintf(stderr, "main(): freopen stderr to /dev/null failed\n");
    #else
    freopen("nul", "w", stdout);
    freopen("nul", "w", stderr);
    #endif
  }
  if(cli_opt_detach && has_x) {
    Tcl_FindExecutable(argv[0]); /* tcl stores executable name for its internal usage */
    interp = Tcl_CreateInterp(); /* create the tcl interpreter */
    Tcl_AppInit(interp); /* execute our init function */
    Tk_MainLoop(); /* ok, now all done go into the event loop */
  } else { /* ... else start tcl or tk main loop and enter interactive mode (tcl shell) */
    if(has_x) Tk_Main(1, argv, Tcl_AppInit);
    else     Tcl_Main(1, argv, Tcl_AppInit);
  }
  return(0);
}

