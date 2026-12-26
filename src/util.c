/* File: util.c
 *
 * This file is part of XSCHEM,
 * a schematic capture and Spice/Vhdl/Verilog netlisting tool for circuit
 * simulation.
 * Copyright (C) 1998-2024 Stefan Frederik Schippers
 *
 * General-purpose memory / string / file / debug utilities, extracted
 * verbatim from editprop.c (behavior-preserving move; no logic changes).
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

/* issue 2391: program_file() reads the link /proc/self/exe (readlink()) and resolves a path
 * (realpath()). The feature level the build names (config.h: _XOPEN_SOURCE with no value)
 * declares neither, so this file asks for POSIX of 2008, before any header, the way save.c
 * does. Not where the system declares them all by itself (Apple); the other platform's branch
 * is not touched. */
#if defined(__unix__) && !defined(__APPLE__)
#define _POSIX_C_SOURCE 200809L
#endif
#include <stdarg.h>
#include "xschem.h"

int my_strcasecmp(const char *s1, const char *s2)
{
  while(tolower(*s1) == tolower(*s2)) {
    if (*s1 == '\0') return 0;
    s1++;
    s2++;
  }
  return tolower(*s1) - tolower(*s2);
}
char *my_strcasestr(const char *haystack, const char *needle)
{
  const char *h, *n;
  int found = 0;
  if(needle[0] == '\0') return (char *)haystack;

  for(h = haystack; *h; h++) {
    found = 1;
    for(n = needle; *n; n++) {
      const char *hh = h + (n - needle);
      dbg(1, "%c   %c\n", *hh, *n);
      if(toupper(*hh) != toupper(*n)) {
        found = 0;
        break;
      }
    }
    if(found) return (char *)h;
  }
  return NULL;
}
int my_strncasecmp(const char *s1, const char *s2, size_t n)
{
  if (n == 0) return 0;
  while(tolower(*s1) == tolower(*s2)) {
    if (--n == 0) return 0;
    if (*s1 == '\0') return 0;
    s1++;
    s2++;
  }
  return tolower(*s1) - tolower(*s2);
}
/* same as case insensitive strcmp(), but allow '1, true, on, yes' for true value
 * any integer > 0 on str considered as 1
 * both in str and boolean */
int strboolcmp(const char *str, const char *boolean)
{
  int retval, s = 0, b = 0;
  int strval = -1;
  if(!my_strcasecmp(boolean, "true")) b = 1;
  else if(!my_strcasecmp(boolean, "false")) b = 0;
  else b = -1;
  if(isonlydigit(str)) {
    strval = atoi(str);
    s = strval ? 1 : 0;
  }
  else if(!my_strcasecmp(str, "true") ||
     !my_strcasecmp(str, "on") ||
     !my_strcasecmp(str, "yes")) s = 1;
  else if(!my_strcasecmp(str, "false") ||
     !my_strcasecmp(str, "off") ||
     !my_strcasecmp(str, "no")) s = 0;
  else s = -1;
  if(s == -1 || b == -1) retval = strcmp(str, boolean);
  else retval = (s != b);
  dbg(2, "strboolcmp(): str=%s boolean=%s retval=%d\n", str, boolean, retval);
  return retval;
}
/* return lenght of line and skip */
size_t my_fgets_skip(FILE *fd)
{
  enum { SIZE = 1024 };
  char buf[SIZE];
  size_t line_len = 0, len;

  while(fgets(buf, SIZE, fd)) {
    len = strlen(buf);
    line_len += len;
    if(len > 0 && buf[len - 1] == '\n') break;   /* guard len==0 (NUL-leading line) -> buf[-1] OOB */
  }
  return line_len;
}
/* caller should free allocated storage for s */
char *my_fgets(FILE *fd, size_t *line_len)
{
  enum { SIZE = 1024 };
  char buf[SIZE];
  char *s = NULL;
  size_t len;

  if(line_len) *line_len = 0;
  while(fgets(buf, SIZE, fd)) {
    my_strcat(_ALLOC_ID_, &s, buf);
    len = strlen(buf);
    if(line_len) *line_len += len;
    if(len > 0 && buf[len - 1] == '\n') break;   /* guard len==0 (NUL-leading line) -> buf[-1] OOB */
  }
  return s;
}
/* split a string into tokens like standard strtok_r,
 * if keep_quote == 0:
 *   if quote string is not empty any character matching quote is considered a quoting
 *   character, removed from input and all characters before next quote are considered
 *   as part of the token. backslash can be used to enter literal quoting characters and
 *   literal backslashes. Escaping backslash is removed from tokens.
 * if keep_quote == 1:
 *   keep quotes and backslahes
 * if keep_quote == 4:
 *   remove quoting characters, keep backslashes
 * if quote is empty no backslash/quote is removed from input and behavior is identical
 * to strtok_r
 *
 * Example:
 * my_strtok_r("aaa \\\"bbb\\\" \"ccc ddd\" eee", " ", "\"", 0);
 * aaa
 * "bbb"
 * ccc ddd
 * eee
 *
 * my_strtok_r("aaa \\\"bbb\\\" \"ccc ddd\" eee", " ", "\"", 1);
 * aaa
 * \"bbb\"
 * "ccc ddd"
 * eee
 *
 * my_strtok_r("aaa \\\"bbb\\\" \"ccc ddd\" eee", " ", "\"", 4);
 * aaa
 * \"bbb\"
 * ccc ddd
 * eee
 *
 */
char *my_strtok_r(char *str, const char *delim, const char *quote, int keep_quote, char **saveptr)
{
  char *tok;
  int q = 0; /* quote */
  int e = 0; /* escape */
  int ne = 0; /* number of escapes / quoting chars to remove */
  if(str) { /* 1st call */
    *saveptr = str;
  }
  while(**saveptr && strchr(delim, **saveptr) ) { /* skip separators */
    ++(*saveptr);
  }
  tok = *saveptr; /* start of token */
  while(**saveptr && (e || q || !strchr(delim, **saveptr)) ) { /* look for sep. marking end of current token */
    if(ne) *(*saveptr - ne) = **saveptr; /* shift back eating escapes / quotes */
    if(!e && strchr(quote, **saveptr)) {
      q = !q;
      if(!(keep_quote & 1)) ++ne; /* remove quoting character */
    }
    if(quote[0] && !e && **saveptr == '\\') { /* do not skip backslashes either */
      e = 1;
      if(!(keep_quote & 5)) ++ne; /* remove escaping backslash */
    } else e = 0;
    ++(*saveptr);
  }
  if(**saveptr) {
    **saveptr = '\0'; /* mark end of token */
    if(ne) *(*saveptr - ne) = **saveptr; /* shift back eating escapes / quotes */
    ++(*saveptr);     /* if not at end of string advance one char for next iteration */
  } else if(ne) *(*saveptr - ne ) = **saveptr; /* shift back eating escapes / quotes */
  if(tok[0]) return tok; /* return token */
  else return NULL; /* no more tokens */
}
size_t my_strdup(int id, char **dest, const char *src) /* empty source string --> dest=NULL */
{
 size_t len;

 if(*dest == src && src!=NULL)
   dbg(0, "my_strdup(): WARNING: src == *dest == %p, id=%d\n", src, id);
 if(src!=NULL && src[0]!='\0')  {
   len = strlen(src)+1;
   my_realloc(id, dest, len);
   memcpy(*dest, src, len);
   dbg(3,"my_strdup(%d,): duplicated string %s\n", id, src);
   return len-1;
 } else if(*dest) {
   my_free(_ALLOC_ID_, dest);
   dbg(3,"my_strdup(%d,): freed destination ptr\n", id);
 }

 return 0;
}
/* 20171004 copy at most n chars, adding a null char at end */
void my_strndup(int id, char **dest, const char *src, size_t n) /* empty source string --> dest=NULL */

{
 if(*dest!=NULL) {
   dbg(3,"  my_strndup:  calling my_free\n");
   my_free(_ALLOC_ID_, dest);
 }
 if(src!=NULL && src[0]!='\0')
 {
  /* 20180924 replace strndup() */
  char *p = memchr(src, '\0', n);
  if(p) n = p - src;
  *dest = my_malloc(id, n+1);
  if(*dest) {
    memcpy(*dest, src, n);
    (*dest)[n] = '\0';
  }
  /* *dest=strndup(src, n); */

  dbg(3,"my_strndup(%d,): duplicated string %s\n", id, src);
 }
}
/* replace TABs with required number of spaces
 * User must free returned string */
char *my_expand(const char *s, int tabstop)
{
  char pad[200];
  size_t spos = 0;
  char *t = NULL;
  const char *sptr = s;

  if(!s) {
    return NULL;
  }
  my_strcat2(_ALLOC_ID_, &t, "");
  while(*sptr) {
    if(*sptr == '\t') {
      int i;
      size_t npad = tabstop - spos % tabstop;
      for(i = 0; i < npad; i++) pad[i] = ' ';
      pad[i] = '\0';
      spos += npad;
    } else {
      pad[0] = *sptr;
      pad[1] = '\0';
      spos++;
    }
    my_strcat2(_ALLOC_ID_, &t, pad);
    if(*sptr == '\n') spos = 0;
    sptr++;
  }
  return t;
}
void dbg(int level, char *fmt, ...)
{
  if(debug_var>=level) {
    va_list args;
    va_start(args, fmt);
    vfprintf(errfp, fmt, args);
    va_end(args);
  }
}

/* Keep at most this many Xschem.log[.N] files per directory: repeated sessions
 * (every GUI run opens a fresh one) must not pile up logs without bound. */
#define ACTIONLOG_KEEP 10

/* Build the Nth action-log name ("Xschem.log" for 0, "Xschem.log.<n>" otherwise). */
static void actionlog_name(char *out, size_t sz, const char *dir, int n)
{
  if(n == 0) my_snprintf(out, sz, "%s/Xschem.log", dir);
  else       my_snprintf(out, sz, "%s/Xschem.log.%d", dir, n);
}

/* Snapshot of the launch command line, taken BEFORE process_options() runs: that parser permutes
 * argv in place (it compacts non-option arguments forward over consumed flag slots and NUL-splits
 * "--opt=val" at the '='), so a post-parse dump silently drops flags, duplicates file arguments and
 * amputates =values (adversarial review wf_a23dea5b). Newlines/CRs are escaped and whitespace-
 * containing or empty args are brace-wrapped, so the "# launch:" header stays ONE Tcl comment line
 * -- a raw newline inside an argument would break out of the comment and EXECUTE on replay.
 * Issue 2391: the byte 0x1a is written as the four characters \x1a: Tcl's `source` ends a file
 * at that byte, so a raw one in the head left every line of the session unread at a replay. */
static char *launch_line = NULL;
static char *launch_argv0 = NULL; /* issue 2391: the program's name as it was started, for program_file() */
void snapshot_launch_line(int lc, char **lv)
{
  size_t need = 1;
  int i;
  const char *p;
  char *o;
  if(lc > 0 && lv[0]) my_strdup(_ALLOC_ID_, &launch_argv0, lv[0]);
  for(i = 0; i < lc; ++i) need += (lv[i] ? strlen(lv[i]) : 0) * 4 + 4;
  launch_line = my_malloc(_ALLOC_ID_, need);
  o = launch_line;
  for(i = 0; i < lc; ++i) {
    int wrap;
    if(!lv[i]) continue;
    wrap = (lv[i][0] == '\0' || strpbrk(lv[i], " \t") != NULL);
    if(i) *o++ = ' ';
    if(wrap) *o++ = '{';
    for(p = lv[i]; *p; ++p) {
      if(*p == '\n')      { *o++ = '\\'; *o++ = 'n'; }
      else if(*p == '\r') { *o++ = '\\'; *o++ = 'r'; }
      else if(*p == '\x1a') { *o++ = '\\'; *o++ = 'x'; *o++ = '1'; *o++ = 'a'; }
      else *o++ = *p;
    }
    if(wrap) *o++ = '}';
  }
  *o = '\0';
}

/* issue 2391: the file this program runs from, resolved, into `out` (empty where nothing is
 * known). On Linux the kernel's own answer: the link /proc/self/exe names the real file, whether
 * the program was started through a symbolic link, by a bare name found on PATH or by a relative
 * path. Where that link is not there (another unix): the name as started, a bare name looked up
 * on the entries of PATH (an empty entry is not tried, where a shell takes it for the folder
 * it stands in), then resolved by realpath(). Elsewhere (Windows), and where nothing resolves:
 * the name as it was started. doc/claude/issues/2391-*.md */
static void program_file(char *out, size_t sz)
{
  out[0] = '\0';
#ifdef __unix__
  {
    char buf[PATH_MAX];
    char cand[PATH_MAX];
    ssize_t n = readlink("/proc/self/exe", buf, sizeof(buf) - 1);
    if(n > 0) {
      buf[n] = '\0';
      my_strncpy(out, buf, sz);
      return;
    }
    if(!launch_argv0 || !launch_argv0[0]) return;
    cand[0] = '\0';
    if(strchr(launch_argv0, '/')) my_strncpy(cand, launch_argv0, S(cand));
    else {
      const char *path = getenv("PATH");
      const char *b = path, *e;
      struct stat st;
      while(b && *b) {
        e = strchr(b, ':');
        if(!e) e = b + strlen(b);
        if(e > b && (size_t)(e - b) + strlen(launch_argv0) + 2 < sizeof(buf)) {
          memcpy(buf, b, (size_t)(e - b));
          buf[e - b] = '/';
          strcpy(buf + (e - b) + 1, launch_argv0);
          if(!stat(buf, &st) && S_ISREG(st.st_mode) && !access(buf, X_OK)) {
            my_strncpy(cand, buf, S(cand));
            break;
          }
        }
        b = *e ? e + 1 : e;
      }
    }
    if(cand[0] && realpath(cand, buf)) my_strncpy(out, buf, sz);
    else my_strncpy(out, cand[0] ? cand : launch_argv0, sz);
  }
#else
  if(launch_argv0) my_strncpy(out, launch_argv0, sz);
#endif
}

/* issue 2391: one line of the log's head, `# <key>: <text>`, as ONE Tcl comment whatever the
 * text holds: a newline or a carriage return in it is written as the two characters \n or \r
 * (a raw one would end the comment, and the rest would be EXECUTED when the log is given
 * again), the byte 0x1a as the four characters \x1a (Tcl's `source` ends the file at a raw
 * one: no line of the session would be read), and a text that ends in a backslash gets a
 * space after it (a backslash before the line's end joins the next line of the file to the
 * comment: a command would be lost). */
static void head_comment(FILE *fp, const char *key, const char *text)
{
  const char *p;
  char last = '\0';
  fprintf(fp, "# %s: ", key);
  for(p = text; *p; ++p) {
    if(*p == '\n') fputs("\\n", fp);
    else if(*p == '\r') fputs("\\r", fp);
    else if(*p == '\x1a') fputs("\\x1a", fp);
    else fputc(*p, fp);
    last = *p;
  }
  if(last == '\\') fputc(' ', fp);
  fputc('\n', fp);
}

/* Action log (Phase 0).
 *
 * Opens a per-session log of user actions, each line a replayable `xschem ...`
 * Tcl command (call sites are added in later phases). The file is a SEPARATE
 * stream from errfp (the debug/stderr log) so replayable commands never mix
 * with debug output.
 *
 * Location: the directory given by --logdir (created if absent; if it cannot be
 * created this is fatal, per spec), else the temp dir ($TMPDIR, else /tmp) since
 * the log is a disposable artifact (issue 0038); the cwd is used only as a last
 * resort when no temp dir exists.
 * Name: the first free name in the sequence Xschem.log, Xschem.log.1, ...
 * (same idiom as the untitled.sch namer in save.c).
 *
 * Phase-0 policy: only open the log for an interactive session (has_x) or when
 * --logdir was given explicitly. This keeps headless/script/test runs from
 * creating a log at all, while letting automation opt in by passing --logdir.
 * --nolog disables logging entirely (and, on the Tcl side, the CIW auto-open;
 * see issue 0002): combining it with --logdir is contradictory and fatal. */
void init_action_log(void)
{
  char dir[PATH_MAX];
  char fname[PATH_MAX];
  struct stat buf;
  int i;

  if(cli_opt_nolog) {
    if(cli_opt_logdir[0]) {
      fprintf(stderr, "xschem: --nolog and --logdir are mutually exclusive, aborting.\n");
      exit(EXIT_FAILURE);
    }
    return;
  }
  /* issue 2391: a question for the version ALONE is no session; with --logdir beside it no log
   * is opened and no folder is made. The version option does not end the program where it is
   * read: where something is given to run after it (a script, a command, Tcl for the start,
   * a sheet's name) that is a session, and its log is written as it always was. */
  if(cli_opt_version && !cli_opt_tcl_script[0] && !cli_opt_tcl_post_command && !cli_opt_tcl_command
     && !cli_opt_preinit_command && !cli_opt_filename[0]) return;
  if(!has_x && !cli_opt_logdir[0]) return;

  if(cli_opt_logdir[0]) {
    my_strncpy(dir, cli_opt_logdir, S(dir));
    if(stat(dir, &buf)) {            /* does not exist (or not accessible) */
      if(mkdir(dir, 0777)) {         /* create it; honors umask */
        fprintf(stderr, "xschem: cannot create log directory '%s', aborting.\n", dir);
        exit(EXIT_FAILURE);
      }
    } else if(!S_ISDIR(buf.st_mode)) {
      fprintf(stderr, "xschem: log path '%s' exists but is not a directory, aborting.\n", dir);
      exit(EXIT_FAILURE);
    }
  } else {
    /* No --logdir: the action log is a disposable test/replay artifact, so
     * default it to the temp dir ($TMPDIR, else /tmp) rather than the cwd. This
     * stops interactive runs launched from the source tree (repo root or src/)
     * from littering it with Xschem.log[.N] files (issue 0038). Fall back to the
     * cwd only when no temp dir is usable (e.g. a platform without /tmp). */
    const char *tmp = getenv("TMPDIR");
    if(!tmp || !tmp[0]) tmp = "/tmp";
    if(!stat(tmp, &buf) && S_ISDIR(buf.st_mode)) my_strncpy(dir, tmp, S(dir));
    else my_strncpy(dir, ".", S(dir));
  }

  /* Pick a slot in [0, ACTIONLOG_KEEP): reuse the first free one; if all are taken,
   * recycle (truncate) the OLDEST so the count stays capped instead of growing without
   * bound. The oldest is almost never a concurrently-open session (those have recent
   * mtimes), so this rarely clobbers a live log. */
  {
    int slot = -1, oldest = 0;
    time_t oldest_mtime = 0;
    for(i = 0; i < ACTIONLOG_KEEP; ++i) {
      actionlog_name(fname, S(fname), dir, i);
      if(stat(fname, &buf)) { slot = i; break; }   /* free slot */
      if(i == 0 || buf.st_mtime < oldest_mtime) { oldest_mtime = buf.st_mtime; oldest = i; }
    }
    if(slot < 0) slot = oldest;                     /* all full -> recycle the oldest */
    /* reap the orphan tail (.KEEP, .KEEP+1, ... contiguous) left by older builds that
     * incremented the name without a cap, so an existing pile collapses to the cap */
    for(i = ACTIONLOG_KEEP; ; ++i) {
      actionlog_name(fname, S(fname), dir, i);
      if(stat(fname, &buf)) break;                  /* gap -> tail ends */
      remove(fname);
    }
    actionlog_name(fname, S(fname), dir, slot);
  }

  actionlog_fp = fopen(fname, "w");
  if(!actionlog_fp) {
    /* Not fatal (only directory creation is, per spec): disable logging. */
    fprintf(stderr, "xschem: cannot open log file '%s', action logging disabled.\n", fname);
    return;
  }
  setvbuf(actionlog_fp, NULL, _IOLBF, 0); /* line-buffered, like errfp */
  my_strncpy(actionlog_filename, fname, S(actionlog_filename));
  /* header is a Tcl comment so the log stays source-able for replay */
  fprintf(actionlog_fp, "# xschem action log\n");
  /* record the exact launch (full command line + cwd) so a log found later can be traced
   * back to the invocation that produced it. launch_line is the PRE-process_options snapshot
   * (see snapshot_launch_line above), newline-escaped => still one Tcl comment, replay-safe */
  if(launch_line) fprintf(actionlog_fp, "# launch: %s\n", launch_line);
  {
    char cwdbuf[PATH_MAX];
    /* issue 2391: through head_comment() like the two lines after it: a line end in the
     * folder's name stays inside the comment (written raw, the rest of the name RAN when the
     * log was given again). A name with no line end and no backslash at its end is written
     * as it always was. */
    if(getcwd(cwdbuf, sizeof(cwdbuf))) head_comment(actionlog_fp, "cwd", cwdbuf);
  }
  /* issue 2391: which program wrote this log, and what it was built from: the file it runs from
   * (program_file()) and the version with the commit recorded at its build
   * (xschem_build_commit(), build_commit.c). Comments, like the lines above them. */
  {
    char exe[PATH_MAX];
    char ver[200];
    program_file(exe, S(exe));
    head_comment(actionlog_fp, "executable", exe[0] ? exe : "unknown");
    my_snprintf(ver, S(ver), "%s commit %s", XSCHEM_VERSION, xschem_build_commit());
    head_comment(actionlog_fp, "version", ver);
  }
  dbg(1, "init_action_log(): logging actions to %s\n", fname);
}

/* Mirror one already-formatted action line to the CIW log pane (ciw.tcl).
 * The text travels through a Tcl variable and is never substituted into the
 * eval string, so arbitrary content (braces, brackets, $) cannot be
 * re-interpreted. Safe no-op before the interpreter / the CIW exist. */
static void log_action_echo(const char *str)
{
  if(!has_x || !interp) return;
  tclsetvar("ciw_line", str);
  tcleval("if {[info procs ciw_echo] ne {}} {ciw_echo $ciw_line}");
}

/* --- Outcome-level logging: the select_at holding area -------------------
 * See doc/claude/specs/action_log_absorb.md. A single-slot buffer lets an
 * interactive `select_at` be ABSORBED by a following outcome command
 * (descend) so the log records the stable result, not the coordinate gesture.
 * `descend` is the only consumer today; delete/copy/move can be wired the same
 * way later (add a log_action_<verb>() that absorbs then logs its own line). */

/* issue 2303: the one line of a start that let the selection go and ended in no put-down
 * (start_let_go_note(), save.c), into the log's file alone: not mirrored to the Command window
 * (the rule of issue 2278), not the line of a thing's start (hand_start_line()), and no word
 * to a wrapper that its command has logged itself (actionlog_cmd_logged). */
void start_let_go_write(void)
{
  if(!actionlog_fp || actionlog_suppress) return;
  fputs(START_LET_GO_LINE "\n", actionlog_fp);
}

static void log_front_due(const char *line); /* issue 2313: the window's line, with the writers below */

/* Commit any held select_at line to the log + CIW, then clear the slot.
 * Called at the top of log_action() so a held click always precedes the next
 * action; a no-op when nothing is held. */
static int actionlog_flushing = 0; /* 1 while the held click's line is being written (below) */
void log_action_flush_pending(void)
{
  char line[300];
  int depth = actionlog_suppress;
  if(!actionlog_pending[0]) return;
  my_strncpy(line, actionlog_pending, S(line));
  actionlog_pending[0] = '\0';       /* clear BEFORE re-logging (breaks recursion) */
  actionlog_pending_inst = -1;
  /* a click's line is never the line of the start of a thing in hand (issue 2117): the
   * writer that follows it here answers for itself (log_action(), log_action_noecho()) */
  /* ISSUE 2328 -- THE HELD LINE IS WRITTEN WHATEVER THE DEPTH OF A SCOPE THAT KEEPS LINES OUT
   * (actionlog_suppress). The click was made outside every scope (inside one nothing is
   * held: log_action_stash_select_at()), so it is no line of the scope. The writers test the
   * scope before they come here; the end of xschem (xwin_exit(), xinit.c) and a way down
   * that finds its window busy (descend_busy_say_how(), actions.c) come here inside one too,
   * and the line, taken out of the slot above, was then dropped by log_action(): a replay
   * run by a script whose file ends xschem, or a way down inside a command made of several,
   * left a log without the click, and a Delete after it took nothing when the log was given
   * again. The depth is put aside for this one write and put back. The word to a wrapper
   * (actionlog_cmd_logged) stays set by the write, inside a scope as outside one: a wrapper
   * whose command made the click's line be written (a way down that found its window busy)
   * then writes no line of its own, and a line of a way down that was not made, after the
   * click's, would go down into the block the click selected when the log is given again. */
  actionlog_suppress = 0;
  actionlog_flushing = 1;
  log_action("%s", line);            /* now a real write + CIW echo */
  actionlog_flushing = 0;
  actionlog_suppress = depth;
}

/* Stash a provisional select_at from the interactive selection funnel instead
 * of writing it immediately. `inst` is the instance the click selected, or -1
 * if the hit was not a single instance (only instance targets are absorbable).
 * A prior held line (a click with no follow-up) is flushed first, so at most
 * one select_at is ever pending. */
void log_action_stash_select_at(double x, double y, int add, int inst, int click, double pick, double wpick)
{
  char pickword[40], wireword[40];
  if(!actionlog_fp || actionlog_suppress) return;
  log_action_flush_pending();
  if(start_let_go_due(0)) start_let_go_write(); /* issue 2303: before this click's line, after an older one's */
  /* issue 2313: the click is work in the window it was made in, and its held line may be
   * written when another window is in front: that window's line is written now */
  log_front_due("xschem select_at");
  /* THE LINE NAMES THE PLACE THE CLICK READ (issue 2225, the repair pass). Where the crosshair
   * stands for the pointer (action_follows_crosshair(): the Cadence settings) a click reads
   * the grid-snapped place, and that is what is written: the interactive funnel hands the raw
   * mouse in and it is snapped here (idempotent on a place already snapped), the line it has
   * always been. Where NO crosshair stands for the pointer (the stock settings) a click reads
   * the arrow's own place (action_pos(), issue 2162), and the snapped place written here was
   * another one: the line given again found another object than the click, or none (a
   * highlight click replayed onto another net; a click and Delete deleted another device).
   * There the place is written as it was handed in.
   * click: 1 from the interactive funnel (select_object()), 0 from the COMMAND
   * `xschem select_at x y`. The command reads the place it is given, with and without a
   * crosshair, so its line names the place given and is never snapped: snapped, the line of a
   * place off the grid named another place than the command read, and the log given again
   * took another object (a log of the stock settings given again under the crosshair by a
   * typed `source` wrote such lines). A place on the grid gives the line it always gave. */
  /* THE LINE CARRIES THE PICK DISTANCE OF THE SESSION'S VIEW (issue 2250). A place beside a
   * wire, a line, an arc or a rectangle's border finds it only within a distance that follows
   * the zoom (findnet.c), and the view is not in the log: the arrow's own place, given again in
   * a view zoomed further in, found nothing, and a place in a device's box near a wire's end,
   * given again in a view zoomed further out, found the wire. `pick` is that distance in the
   * sheet's units, 0 for
   * none: the funnel hands the view's in (select_object()), the command the one it was given
   * (`xschem select_at x y -pick <d>`, which then looks with it), so a log given again by a
   * typed `source` writes a second log with the same words. It is written on EVERY click's
   * line, also where the click read the snap point (the crosshair stands for the pointer): a
   * snap point one step beside a wire took the wire in the session and found nothing when the
   * line was given again in a view zoomed in three steps or more, the same fault at another
   * place. That line names the snap point as it always did and ends with the word. A line
   * without the word, of an older log or typed, is read with the view's own distance, as
   * before. */
  /* AND THE DISTANCE A WIRE ANSWERED FROM, WHERE THAT WAS ANOTHER ONE (issue 2385). Where a
   * crosshair stands for the pointer a wire answers from one snap step at most (findnet.c),
   * the other kinds from the view's distance: `wpick` is the wire's, in the sheet's units, 0
   * for none, and it is written as ` -wire <d>` after the view's word where the two differ.
   * Without it the line of a click that took a device two snap steps from a wire's end, or
   * nothing two steps beside a wire, would find the WIRE when given again (`-pick` alone is
   * read for every kind, as the lines of the logs written before this have it). */
  pickword[0] = '\0';
  wireword[0] = '\0';
  if(click && action_follows_crosshair()) { x = snap_to_grid(x); y = snap_to_grid(y); }
  if(pick > 0.0) my_snprintf(pickword, S(pickword), " -pick %.10g", pick);
  if(wpick > 0.0 && wpick != pick) my_snprintf(wireword, S(wireword), " -wire %.10g", wpick);
  if(x == 0.0) x = 0.0; /* never "-0" in the log */
  if(y == 0.0) y = 0.0;
  my_snprintf(actionlog_pending, S(actionlog_pending),
              "xschem select_at %.10g %.10g%s%s%s", x, y, add ? " add" : "", pickword, wireword);
  actionlog_pending_inst = inst;
}

/* Log a descend at the outcome level: `xschem <verb> -inst <name>` (verb =
 * "descend" or "descend_symbol"). The -inst form is SELF-CONTAINED: it selects
 * the instance itself on replay, so the line stays faithful even when the
 * recording-time selection came from an unlogged path (e.g. the hi_descend
 * dialog selects programmatically -- issue 0071 atom 3 review finding). If a
 * held select_at selected this same instance, ABSORB it (drop it) so the
 * descend line stands alone; otherwise the held line flushes normally ahead. */
void log_action_descend(const char *verb, int inst_n, const char *instname)
{
  if(actionlog_pending[0] && actionlog_pending_inst == inst_n) {
    actionlog_pending[0] = '\0';     /* absorb: the select_at is subsumed by the descend */
    actionlog_pending_inst = -1;
  }
  log_action("xschem %s -inst %s", verb, instname);
}

/* issue 2117: 1 WHEN THE TEXT IS A COMMENT AS A WHOLE: it has a line that starts with `#` (after
 * blanks and tabs) and every other physical line of it is blank. Such a text is never the line of
 * a thing's start (log_action(), log_action_noecho()). One live line makes the text a command:
 * two lines put into the Command window's entry, the first a comment, are written here as ONE
 * text, and the copy its second line takes in hand has that text for its start. Read line by
 * line and nothing cleverer: a backslash at the end of a comment's line is not followed, so the
 * line after it counts as live. */
static int log_text_is_comment(const char *s)
{
  int seen = 0;
  if(!s) return 0;
  while(*s) {
    while(*s == ' ' || *s == '\t' || *s == '\r') s++;
    if(*s == '#') seen = 1;
    else if(*s && *s != '\n') return 0;
    while(*s && *s != '\n') s++;
    if(*s) s++;
  }
  return seen;
}

/* ISSUE 2254 -- THE LOG IS WRITTEN IN THE ENCODING IT IS READ IN. A line of the log is text
 * that Tcl handed over, and Tcl holds text as UTF-8 whatever the system's encoding is. The
 * writers below put those bytes into the file as they were. A replay reads the file with
 * `source`, which reads in the SYSTEM's encoding. Where that is UTF-8 the two agree, and a
 * name with a letter outside ASCII comes back as it was written. Where it is not (an xschem
 * started with LC_ALL=C or LANG=C, and every xschem that another xschem starts: xschem.tcl
 * sets env(LC_ALL) to C for its children) they do not: a file `wir<e acute>.log` whose name
 * is two bytes on disk is two letters to that xschem, each was written as two bytes more,
 * and the name read back was four letters: the logged line could not be given again
 * (`# replay: cannot read action log`). Now, where the system's encoding is not UTF-8, a
 * line is written in the system's encoding, so that `source` reads back the text that was
 * written, and the file holds the name as the disk has it. A text that the system's
 * encoding cannot hold (a letter typed through Tk that has no place in it) does not come
 * back from the conversion as it went in: it is written as before, byte for byte.
 * Where the system's encoding is UTF-8 nothing is converted and nothing is asked: every
 * byte of the file is as it was. The reader is not changed, so a log written before is read
 * as before. log_external() answers 1 where a line must be converted; log_put() writes one
 * text, converted or as it is. The length of a formatted line is taken from a write to
 * /dev/null, as log_action() takes it from its write to the file. */
static FILE *log_null_fp = NULL;
static int log_external(void)
{
  const char *e;
  if(!interp) return 0;
  e = Tcl_GetEncodingName(NULL);
  if(!e || !strcmp(e, "utf-8")) return 0;
  /* the null device, to measure a line's length (vfprintf); where it cannot be opened the
   * writer takes the road it took before issue 2254 */
#ifdef __unix__
  if(!log_null_fp) log_null_fp = fopen("/dev/null", "w");
#else
  if(!log_null_fp) log_null_fp = fopen("NUL", "w");
#endif
  return log_null_fp ? 1 : 0;
}

static void log_put(const char *s)
{
  Tcl_DString ext, back;
  Tcl_UtfToExternalDString(NULL, s, -1, &ext);
  Tcl_ExternalToUtfDString(NULL, Tcl_DStringValue(&ext), Tcl_DStringLength(&ext), &back);
  if(!strcmp(Tcl_DStringValue(&back), s))
    fwrite(Tcl_DStringValue(&ext), 1, (size_t)Tcl_DStringLength(&ext), actionlog_fp);
  else fputs(s, actionlog_fp);
  Tcl_DStringFree(&ext);
  Tcl_DStringFree(&back);
}

/* ISSUE 2313 -- WORK IN ANOTHER WINDOW THAN THE ONE THE LOG HAS IN FRONT IS PRECEDED BY THAT
 * WINDOW'S OWN LINE. With a separate schematic window open (the tabs off; with the tabs on a
 * window made by Ctrl-n, by the Library Manager's `New window` or by `xschem load_new_window
 * ... -window`; a tab detached to a window) the window in front follows the pointer, the
 * keyboard focus, a key, a posted menu, a script's switch and the product's own switches,
 * and none of them writes a line. The lines of the work that followed named no window, and
 * the log given again carried them out in the window the replay had in front: the wire and
 * the save of one window landed in another one's sheet and that file was written.
 * The writers below (log_action(), log_action_noecho(), and the click that
 * log_action_stash_select_at() holds) now ask, before a line that is no comment, which
 * window the LOG has in front, and where the schematic window in front is another one they
 * first write the line a click on a tab writes, `xschem new_schematic switch <window>
 * <file>`. A window that only came in front and saw no work gets no line.
 * - log_front_ctx is the window the log has in front: the one in front when the last live
 *   line was written; the one a window's line names; a window made since the last live line
 *   (the door that opens a window leaves it in front, at a replay too, whether its line is
 *   written before the window is made or after); after a close, the window the close left
 *   in front (log_front_command_end()). NULL where that is not known: the next live line
 *   then gets its window's line.
 * - Only while the session holds a separate schematic window (log_front_separate()). With
 *   tabs alone nothing is asked and no byte of the log moves: the tabs' own doors write the
 *   tab's line (tab_by_hand, xschem.tcl).
 * - A Waveforms window holds no sheet: no line names its place, and a line written while it
 *   is in front gets none.
 * - A LINE BELONGS TO THE WINDOW ITS COMMAND BEGAN IN. A line written in the middle of its
 *   command is written in that window, and the window in front as it is written is the
 *   one. Two kinds of line are written after their command left ANOTHER window in front,
 *   and there the window the command began in is asked instead:
 *   the line of a door that made a window (the window in front as it is written was made
 *   since the last live line): the window in front as the command began (log_front_begin())
 *   gets its line first, where the log has another one in front, so that a door which
 *   reads its own window (`xschem schematic_in_new_window`: the block selected there) is
 *   carried out at a replay where it was used;
 *   the own line of a stretch that wrote no line (`xschem log_action -suppress push` ...
 *   `pop`: a replay run inside the session, a command made of several) which left another
 *   window in front, given by Tcl right after it: the window in front as the stretch began
 *   (log_front_stretch()), never the one it arrived in.
 *   After either the log's window is the one in front as the line is written.
 * - Until the first live line of the session the windows that the start opened are known
 *   (log_front_start(): the list taken where a typed line or a menu's pick begins, at a key
 *   or a button of a drawing area and at an outermost Enter of one), and with a separate
 *   schematic window among them the log's window is not known: the first line of work gets
 *   its window's line.
 * - The line names the sheet the window showed when the command began (log_front_begin():
 *   an event of a drawing area, a typed line or a menu's pick as they begin, the end of a
 *   command that wrote a line, or that left another window in front which the log knows; a
 *   key or a button of a drawing area also where it is carried out inside another command),
 *   because a command that changes the sheet may write its line after it did. Where the
 *   window came in front after that moment the line names the place alone.
 * - The close of a window that is not in front is carried out with that window's context
 *   lent to it; the window in front is the one that lent it (log_front_loan(), from
 *   destroy_window(), xinit.c): the close's line closes the window of its name from the
 *   window in front, which stays in front, in the session and at a replay.
 * - It is no command's own line: the word to a wrapper (actionlog_cmd_logged) and the note
 *   of a thing that just came in hand (hand_start_line(), save.c) are left as they were. It
 *   is mirrored to the Command window as a tab's line is. */
static Xschem_ctx *log_front_ctx = NULL;
static Xschem_ctx *log_front_seen[MAX_NEW_WINDOWS]; /* the tabs and windows at the last live line */
static Xschem_ctx *log_front_begin_ctx = NULL;      /* the window in front when the command began */
static char log_front_begin_sheet[PATH_MAX];        /* ... and the sheet it showed */
static int log_front_wrote = 0;                     /* a live line was written since the command began */
static Xschem_ctx *log_front_entry_ctx = NULL;      /* the window in front when the outermost command began */
static Xschem_ctx *log_front_lender = NULL;         /* the window in front while its context is lent (below) */
static int log_front_went = 0;                      /* the window the log had in front was closed */
static int log_front_live = 0;                      /* a live line was written in this session */
static int log_front_given = 0;                     /* the line is given by Tcl (xschem log_action <line>) */
static int log_front_dark = 0;                      /* a stretch that writes no line: 1 it runs, 2 its own line may follow */
static Xschem_ctx *log_front_dark_ctx = NULL;       /* the window in front when that stretch began */
static char log_front_dark_sheet[PATH_MAX];         /* ... and the sheet it showed */
static Xschem_ctx *log_made_ctx = NULL;             /* issue 2363: the tab or window the door of the line being written made */

static int log_front_separate(void)
{
  int i;
  Xschem_ctx **sx = get_save_xctx();
  for(i = 1; i < MAX_NEW_WINDOWS; ++i) {
    if(sx[i] && !sx[i]->wave_viewer && sx[i]->top_path && sx[i]->top_path[0]) return 1;
  }
  return 0;
}

static void log_front_begin(void)
{
  log_front_begin_ctx = xctx;
  log_front_begin_sheet[0] = '\0';
  if(xctx && xctx->sch[xctx->currsch]) my_strncpy(log_front_begin_sheet, xctx->sch[xctx->currsch], S(log_front_begin_sheet));
}

/* was the window there at the last live line (or, before the first one, at the start) */
static int log_front_known(Xschem_ctx *ctx)
{
  int i;
  for(i = 0; ctx && i < MAX_NEW_WINDOWS; ++i) if(log_front_seen[i] == ctx) return 1;
  return 0;
}

/* until the first live line: the windows that are there, and the log's window, which is the
 * one in front only while no separate schematic window is open */
static void log_front_start(void)
{
  int i;
  Xschem_ctx **sx;
  if(log_front_live) return;
  sx = get_save_xctx();
  for(i = 0; i < MAX_NEW_WINDOWS; ++i) log_front_seen[i] = sx[i];
  log_front_ctx = (!log_front_separate() && xctx && !xctx->wave_viewer) ? xctx : NULL;
}

/* a typed line or a menu's pick begins (xschem log_action -reset, scheduler.c) */
void log_front_unit(void)
{
  log_front_begin();
  if(log_front_dark == 2) log_front_dark = 0;
  log_front_start();
}

/* a command begins (xschem(), scheduler.c); `event`: the kind of the event of a drawing area
 * it is, 0 where it is none; `outermost`: no other command is being carried out. A command
 * inside another one counts where it is a key or a button of a drawing area, which then
 * notes the window that event finds in front (a guard: a foreground wait of the product was
 * not seen to let one through). The windows of the start are noted at a key or a button, and
 * at an outermost Enter too: the pointer's way into a window is then enough, for a first
 * line that comes by no key, button, typed line or menu (the status bar's snap entry) */
void log_front_command_begin(int event, int outermost)
{
  if(outermost) log_front_entry_ctx = xctx;
  else if(event != KeyPress && event != ButtonPress) return;
  if(event) {
    log_front_begin();
    if(log_front_dark == 2) log_front_dark = 0;
    if(event == KeyPress || event == ButtonPress || (outermost && event == EnterNotify)) log_front_start();
  }
}

/* a stretch that writes no line begins (1) or is over (0): xschem log_action -suppress push
 * and pop, scheduler.c. Where it left another window in front, the line that Tcl gives right
 * after it is its own */
void log_front_stretch(int begins)
{
  if(begins) {
    log_front_dark = 1;
    log_front_dark_ctx = xctx;
    log_front_dark_sheet[0] = '\0';
    if(xctx && xctx->sch[xctx->currsch]) my_strncpy(log_front_dark_sheet, xctx->sch[xctx->currsch], S(log_front_dark_sheet));
  } else if(log_front_dark == 1) {
    log_front_dark = (log_front_dark_ctx && xctx != log_front_dark_ctx) ? 2 : 0;
  }
}

/* the line that follows is given by Tcl (1), until it is written (0): xschem log_action
 * <line>, scheduler.c */
void log_front_given_line(int on)
{
  log_front_given = on;
}

/* the context of the window in front is lent to another window for the line that follows
 * (`lender`: the window in front), until it is given back (NULL) */
void log_front_loan(Xschem_ctx *lender)
{
  log_front_lender = lender;
}

/* a tab's or window's context is freed (free_xschem_data(), xinit.c): its address is held
 * nowhere here any more. The next window made may be given the same address, and it is a
 * window made since the last live line, not the one that went. */
void log_front_forget(Xschem_ctx *ctx)
{
  int i;
  for(i = 0; i < MAX_NEW_WINDOWS; ++i) if(log_front_seen[i] == ctx) log_front_seen[i] = NULL;
  if(log_front_ctx == ctx) { log_front_ctx = NULL; log_front_went = 1; }
  if(log_front_begin_ctx == ctx) log_front_begin_ctx = NULL;
  if(log_front_entry_ctx == ctx) log_front_entry_ctx = NULL;
  if(log_front_lender == ctx) log_front_lender = NULL;
  if(log_front_dark_ctx == ctx) log_front_dark_ctx = NULL;
  if(log_made_ctx == ctx) log_made_ctx = NULL;
}

/* the outermost command is done (xschem(), scheduler.c). Where it wrote a live line: the
 * window the log had in front may be gone (the line was a close), and then the one the close
 * left in front is the one a replay has in front after that line; and what is in front now,
 * with the sheet it shows, is what the next line's command begins with. Where it wrote none
 * and left another window in front (a pointer's crossing, a script's switch): that window,
 * with the sheet it shows as it comes in front. Not where that window was made since the last
 * live line: its door's line is still to come, and it is a line of the window the door began
 * in. */
void log_front_command_end(void)
{
  int went = log_front_went;
  log_front_went = 0;
  if(!log_front_wrote) {
    if(xctx != log_front_entry_ctx && log_front_known(xctx)) log_front_begin();
    return;
  }
  log_front_wrote = 0;
  if(went) log_front_ctx = (xctx && !xctx->wave_viewer) ? xctx : NULL;
  log_front_begin();
}

/* before a live line `line` (its text, or the head of its format) is written */
static void log_front_due(const char *line)
{
  static const char sw[] = "xschem new_schematic switch ";
  int i;
  Xschem_ctx **sx;
  Xschem_ctx *f = log_front_lender ? log_front_lender : xctx; /* the window in front */
  if(!f) return;
  sx = get_save_xctx();
  log_front_wrote = 1;
  if(f->wave_viewer) {
    /* a Waveforms window in front: its own line, no window's line, the log's window stays */
  } else if(!log_front_separate()) {
    log_front_ctx = f;
  } else if(line && !strncmp(line, sw, sizeof(sw) - 1)) {
    /* a window's line itself (a click on a tab, a typed switch): the window it names */
    size_t n = strcspn(line + sizeof(sw) - 1, " ");
    const char *w = f->current_win_path;
    log_front_ctx = (w && strlen(w) == n && !strncmp(line + sizeof(sw) - 1, w, n)) ? f : NULL;
  } else {
    Xschem_ctx *w = f;        /* the window the line belongs to */
    const char *sheet = NULL; /* the sheet it showed as the command began, where that is known */
    if(log_front_given && log_front_dark == 2 && log_front_known(log_front_dark_ctx) &&
       !log_front_dark_ctx->wave_viewer) {
      /* the own line of a stretch that wrote none: the window that stretch began in */
      w = log_front_dark_ctx;
      sheet = log_front_dark_sheet;
    } else if(!log_front_known(f)) {
      /* the window in front was made since the last live line: this is the line of the door
       * that made it, a line of the window in front as that door's command began */
      w = log_front_begin_ctx;
      if(!w || w == f || w->wave_viewer || !log_front_known(w)) w = NULL;
      else sheet = log_front_begin_sheet;
    } else if(log_front_begin_ctx == f) {
      sheet = log_front_begin_sheet;
    }
    if(w && log_front_ctx != w && w->current_win_path) {
      const char *argv[3];
      char *m, *buf;
      int argc = 1;
      argv[0] = w->current_win_path;
      /* issue 2358: in an xschem where a Waveforms window took a place the line ends with the
       * word `sheet`: at a replay the line proves its window's name by that sheet (the
       * `new_schematic` branch of the dispatcher, scheduler.c) */
      if(sheet && sheet[0]) {
        argv[1] = sheet; argc = 2;
        if(wave_viewer_was_open(0)) { argv[2] = "sheet"; argc = 3; }
      }
      m = Tcl_Merge(argc, argv);
      buf = my_malloc(_ALLOC_ID_, strlen(m) + sizeof(sw));
      if(buf) {
        strcpy(buf, sw);
        strcat(buf, m);
        if(log_external()) log_put(buf);
        else fputs(buf, actionlog_fp);
        fputc('\n', actionlog_fp);
        log_action_echo(buf);
        my_free(_ALLOC_ID_, &buf);
      }
      Tcl_Free(m);
    }
    log_front_ctx = f;
  }
  if(log_front_dark == 2) log_front_dark = 0;
  log_front_live = 1;
  /* ISSUE 2363 -- THE LOG SAYS WHICH NAME A NEW TAB OR WINDOW GOT. Tabs and windows are named
   * by their place, and a Waveforms window takes a place that no line of the log opens, so a
   * schematic tab or window made after it has another name in the fresh xschem a log is
   * given to. In an xschem where a Waveforms window took a place (wave_viewer_was_open()),
   * the ONE schematic tab or window that is there now and was not there at the live line
   * before this one was made by this line's door (a door writes its line after it made its
   * window): its name is written right after this line as `xschem new_schematic made
   * <name>` (log_made_write()). At a replay that line makes an entry: the session's name
   * beside the name the tab or window got here (replay_made_line, xschem.tcl). Where two
   * or more were made since the live line before, no name is written for any of them. */
  log_made_ctx = NULL;
  if(wave_viewer_was_open(0)) {
    int made = 0;
    for(i = 1; i < MAX_NEW_WINDOWS; ++i) {
      if(sx[i] && !sx[i]->wave_viewer && !log_front_known(sx[i])) { log_made_ctx = sx[i]; ++made; }
    }
    if(made != 1) log_made_ctx = NULL;
  }
  for(i = 0; i < MAX_NEW_WINDOWS; ++i) log_front_seen[i] = sx[i];
}

/* issue 2363: after a live line, the name's line of the tab or window its door made (above) */
static void log_made_write(void)
{
  static const char md[] = "xschem new_schematic made ";
  Xschem_ctx *c = log_made_ctx;
  char buf[sizeof(md) + WINDOW_PATH_SIZE];
  log_made_ctx = NULL;
  if(!c || !actionlog_fp || !c->current_win_path || !c->current_win_path[0] ||
     strlen(c->current_win_path) >= WINDOW_PATH_SIZE) return;
  strcpy(buf, md);
  strcat(buf, c->current_win_path);
  if(log_external()) log_put(buf);
  else fputs(buf, actionlog_fp);
  fputc('\n', actionlog_fp);
  log_action_echo(buf);
}

/* Append one action to the log as a single line and mirror it to the CIW
 * log pane. No-op when logging is disabled. Each call is one line; the
 * trailing newline is added here. */

/* ⚠ THE PANE COPY IS SIZED FROM THE FILE WRITE, AND THAT IS A FIX FOR A REAL
 * CRASH, MEASURED (the `annotate` merge, 2026-09-01). This buffer was
 * `char buf[4096]` with the comment "action lines are short xschem commands",
 * filled by:
 *
 *     #ifdef HAS_SNPRINTF
 *       vsnprintf(buf, S(buf), fmt, args);
 *     #else
 *       vsprintf(buf, fmt, args);
 *     #endif
 *
 * `HAS_SNPRINTF` IS DEFINED NOWHERE IN THIS TREE -- not in config.h, not in
 * scconfig, not on any command line -- so the UNBOUNDED arm is the one that has
 * always been compiled, on every platform, and the safe arm has never once run.
 * The `#ifdef` read as protection and was decoration.
 *
 * WHAT REACHED IT: `xschem callback` logs the invoked command, and a Tk menu
 * entry's `-command` is its whole SCRIPT -- comments included. The Waves
 * `Op Annotate` entry's body is 4971 bytes after the merge (it carries issue
 * 0683's ruling and R505b's cadence gate in prose), and clicking it aborted the
 * process outright: `*** buffer overflow detected ***`, glibc _FORTIFY_SOURCE,
 * inside __vsprintf_internal called from log_action. Not a hang, not a wrong
 * answer -- the editor died on a menu click, with the user's unsaved schematic
 * in it.
 *
 * THE FIX IS EXACT RATHER THAN LARGER. `vfprintf` above already formats the
 * same text and RETURNS ITS LENGTH, so the pane copy is allocated at exactly
 * that size instead of guessed at. A bigger fixed buffer would only move the
 * cliff, and this codebase is C89 (no `snprintf` to reach for). If the count
 * comes back negative -- an output error -- nothing is mirrored, which is the
 * correct answer for text that was not written.
 *
 * ⚠ THE SECOND va_start IS STILL REQUIRED. A va_list may not be reused after
 * being passed to vfprintf; that was already true of the code this replaces. */
void log_action(const char *fmt, ...)
{
  char *buf;
  int n;
  va_list args;
  if(!actionlog_fp || actionlog_suppress) return;
  /* commit any provisional select_at first, so it precedes this line in order.
   * flush clears the buffer BEFORE re-entering here, so no recursion. */
  log_action_flush_pending();
  /* issue 2303: a start that let the selection go and has no line yet gets its line first
   * (start_let_go_note(), save.c); a click's held line is older than that start and is not asked */
  if(!actionlog_flushing) {
    const char *s = fmt;
    if(fmt[0] == '%' && fmt[1] == 's') { va_start(args, fmt); s = va_arg(args, const char *); va_end(args); }
    if(start_let_go_due(!log_text_is_comment(s))) start_let_go_write();
    if(!log_text_is_comment(s)) log_front_due(s); /* issue 2313: the window's line first (above) */
  }
  if(log_external()) { /* issue 2254: in the system's encoding, so that `source` reads it back */
    va_start(args, fmt);
    n = vfprintf(log_null_fp, fmt, args);
    va_end(args);
    if(n >= 0 && (buf = my_malloc(_ALLOC_ID_, (size_t)n + 1))) {
      va_start(args, fmt);
      vsprintf(buf, fmt, args);
      va_end(args);
      log_put(buf);
      my_free(_ALLOC_ID_, &buf);
    }
  } else {
    va_start(args, fmt);
    n = vfprintf(actionlog_fp, fmt, args);
    va_end(args);
  }
  fputc('\n', actionlog_fp);
  /* issue 2117: a text right after a thing came in hand is the line of its start; a text that is
   * a comment as a whole (a report a timer writes, a `# failed:` line) never is */
  {
    const char *s = fmt;
    if(fmt[0] == '%' && fmt[1] == 's') { va_start(args, fmt); s = va_arg(args, const char *); va_end(args); }
    if(!actionlog_flushing && !log_text_is_comment(s)) hand_start_line();
  }
  /* a command line was recorded: let a wrapper (dispatch/context-menu/CIW/menu)
   * skip its own duplicate of the same command (self-log-at-core dedup). */
  actionlog_cmd_logged = 1;
  /* the CIW entry already echoed the typed line; suppress the mirror then */
  if(actionlog_suppress_echo || n < 0) { log_made_write(); return; } /* issue 2363: the name of what the door made */
  buf = my_malloc(_ALLOC_ID_, (size_t)n + 1);
  if(!buf) { log_made_write(); return; }
  va_start(args, fmt);
  vsprintf(buf, fmt, args);
  va_end(args);
  log_action_echo(buf);
  my_free(_ALLOC_ID_, &buf);
  log_made_write(); /* issue 2363 */
}

/* issue 2251: is a line written now (the log is open and no scope keeps lines out)? Asked by a
 * writer whose line costs work to make, so that the work is not done for nothing. */
int log_action_on(void)
{
  return (actionlog_fp && !actionlog_suppress) ? 1 : 0;
}

/* log_action without the CIW mirror: used for commands typed INTO the CIW
 * entry, which ciw_exec already echoes itself (input-tagged) -- mirroring
 * would show them twice. */
void log_action_noecho(const char *fmt, ...)
{
  va_list args;
  if(!actionlog_fp || actionlog_suppress) return;
  /* issue 2193, the repair pass: a click's held `xschem select_at` is written FIRST, as
   * log_action() writes it. This is the writer of a line typed in the Command window whose
   * command wrote no line of its own (`xschem paste`, `place_text`, `place_symbol`,
   * `add_sch_pin -place`, `move_objects dx dy`): without this the typed line landed BEFORE
   * the click that came before it, and the log given again ran the click with the thing in
   * hand (its unselect put the thing down on the sheet) or moved before it selected. The
   * typed line is still written after its command ran, and a `descend` typed there has
   * taken the held click into its own line by then (log_action_descend()).
   * A typed `xschem select_at x y` holds its own line; the held line that IS
   * the line about to be written is dropped, or the typed line stood twice. */
  if(actionlog_pending[0] && fmt[0] == '%' && fmt[1] == 's' && !fmt[2]) {
    va_start(args, fmt);
    if(!strcmp(actionlog_pending, va_arg(args, const char *))) { actionlog_pending[0] = '\0'; actionlog_pending_inst = -1; }
    va_end(args);
  }
  log_action_flush_pending();
  { /* issue 2303: as in log_action() */
    const char *s = fmt;
    if(fmt[0] == '%' && fmt[1] == 's') { va_start(args, fmt); s = va_arg(args, const char *); va_end(args); }
    if(start_let_go_due(!log_text_is_comment(s))) start_let_go_write();
    if(!log_text_is_comment(s)) log_front_due(s); /* issue 2313: as in log_action() */
  }
  if(log_external()) { /* issue 2254: as in log_action() */
    int n;
    char *buf;
    va_start(args, fmt);
    n = vfprintf(log_null_fp, fmt, args);
    va_end(args);
    if(n >= 0 && (buf = my_malloc(_ALLOC_ID_, (size_t)n + 1))) {
      va_start(args, fmt);
      vsprintf(buf, fmt, args);
      va_end(args);
      log_put(buf);
      my_free(_ALLOC_ID_, &buf);
    }
  } else {
    va_start(args, fmt);
    vfprintf(actionlog_fp, fmt, args);
    va_end(args);
  }
  fputc('\n', actionlog_fp);
  { /* issue 2117: as in log_action() */
    const char *s = fmt;
    if(fmt[0] == '%' && fmt[1] == 's') { va_start(args, fmt); s = va_arg(args, const char *); va_end(args); }
    if(!log_text_is_comment(s)) hand_start_line();
  }
  actionlog_cmd_logged = 1;
  log_made_write(); /* issue 2363: as in log_action() */
}

/* Record command OUTPUT/results in the action log as COMMENT lines, so the file
 * stays source-able (a replay `source`s it and comments are ignored) while still
 * carrying the transcript (D1, issue 0070). Each physical line of 'text' gets its
 * own prefix -- '#= ' for normal output, '#! ' for an error -- because an
 * un-prefixed embedded newline would turn a continuation line into live Tcl on
 * replay. The CIW pane echo is done by the Tcl caller (ciw_exec / menu wrapper)
 * with the result/error style tag, so this writes to the file only.
 * Issue 2371: NO SUCH LINE TAKES THE NEXT LINE OF THE LOG WITH IT. The log is given again
 * by `source`, which continues a comment over a backslash at its line's end: a result, an
 * error or a printed text whose line ended in an odd number of backslashes (`set v a\\`
 * answers `a\`) took the live line after it into the comment, and that line did not run.
 * Each physical line that ends so gets one blank after it. The cure is here because every
 * line of a result, of an error and of printed text is written here, whoever hands it
 * over: the Command window (ciw_log_outcome, ciw.tcl), a menu entry's wrapper, ASE-L, the
 * engine's own results (log_action_result()) and the line of an error in the background.
 * A CARRIAGE RETURN ENDS A LINE FOR THE LOG'S READER TOO: `source` reads a bare one as a line
 * end and a pair of carriage return and line feed as one. So the blank also stands after an
 * odd run of backslashes before a carriage return (`a\`, carriage return, line end took the
 * next line), and after a bare carriage return inside the text the prefix is written again:
 * what stood after it was a LIVE line at a replay (a result `a`, carriage return, `set x 1`
 * set the variable; the progress line of a tool that writes carriage returns is the likely
 * road). The same in both branches below. */
static int log_line_ends_odd_backslash(const char *s, size_t n)
{
  size_t k = 0;
  while(k < n && s[n - 1 - k] == '\\') ++k;
  return (int)(k & 1);
}

void log_output(int iserr, const char *text)
{
  const char *pfx = iserr ? "#! " : "#= ";
  const char *p = text;
  const char *q;
  const char *l; /* where the physical line under way began */
  if(!actionlog_fp || actionlog_suppress || !text) return;
  fputs(pfx, actionlog_fp);
  if(log_external()) { /* issue 2254: each physical line in the system's encoding (log_put()) */
    char *line = NULL;
    while(*p) {
      for(q = p; *q && *q != '\n' && *q != '\r'; ++q) ;
      my_strndup(_ALLOC_ID_, &line, p, (size_t)(q - p));
      if(line) log_put(line);
      if(log_line_ends_odd_backslash(p, (size_t)(q - p))) fputc(' ', actionlog_fp);
      p = q;
      if(*p == '\r') {
        fputc('\r', actionlog_fp);
        ++p;
        if(*p && *p != '\n') fputs(pfx, actionlog_fp); /* a bare one: what follows is a comment */
      } else if(*p == '\n') {
        fputc('\n', actionlog_fp);
        ++p;
        if(*p) fputs(pfx, actionlog_fp);
      }
    }
    my_free(_ALLOC_ID_, &line);
    if(p == text || p[-1] != '\n') fputc('\n', actionlog_fp);
    return;
  }
  for(l = p; *p; ++p) {
    int ends = (*p == '\n' || *p == '\r');
    if(ends && log_line_ends_odd_backslash(l, (size_t)(p - l))) fputc(' ', actionlog_fp);
    fputc(*p, actionlog_fp);
    if(ends) l = p + 1;
    /* prefix each further line; a pair of carriage return and line feed is one line end */
    if((*p == '\n' || (*p == '\r' && p[1] != '\n')) && p[1]) fputs(pfx, actionlog_fp);
  }
  if(p == text || p[-1] != '\n') {
    if(log_line_ends_odd_backslash(l, (size_t)(p - l))) fputc(' ', actionlog_fp);
    fputc('\n', actionlog_fp);
  }
}

/* Mirror one human-readable OUTCOME line to BOTH sinks the action log feeds: the
 * log FILE (as a '#= ' comment, so the file stays source-able for replay) and the
 * CIW pane. The companion log_action() call carries the replayable command; this
 * carries the result a user reads ("snap 10 -> 20"). The text travels to Tcl
 * through a variable and is never substituted into the eval string, so content
 * with braces, brackets or '$' cannot be re-interpreted (same rule as
 * log_action_echo above, which owns the same ciw_line variable).
 * Callers: view_snap_change (callback.c), select_net_report (select.c). */
void log_action_result(const char *msg)
{
  if(!msg) return;
  log_output(0, msg);
  if(!has_x || !interp) return;
  tclsetvar("ciw_line", msg);
  tcleval("if {[info procs ciw_echo] ne {}} {ciw_echo $ciw_line}");
}

/* Re-entrant scope guard for actionlog_suppress (issue 0071 Refactor A step 2,
 * the foundation the perform_action() boundary of Refactor B rides on -- see
 * doc/claude/code_analysis/action_log_coverage_audit_and_core_selflog_refactor.md
 * §3.2/§4). actionlog_suppress is a DEPTH COUNTER, not a boolean: the two
 * re-entrancy hazards nest (a REPLAY that re-executes a logged line which is
 * itself a COMPOSITE op calling several already-self-logging cores), so an inner
 * pop must NOT re-open logging while an outer scope is still active. The
 * log_action* / log_output gate `if(!actionlog_fp || actionlog_suppress)` reads
 * any nonzero count as suppressed. push/pop is the SAFE surface; `xschem set
 * actionlog_suppress N` is a HARD absolute set (0 clears any nesting). This is
 * ORTHOGONAL to actionlog_cmd_logged (the wrapper-dedup flag): a suppressed
 * log_action returns BEFORE setting cmd_logged, so a suppressed scope never
 * leaves cmd_logged dirty for the next real action. */
void actionlog_suppress_push(void)
{
  actionlog_suppress++;
}

void actionlog_suppress_pop(void)
{
  if(actionlog_suppress > 0) actionlog_suppress--;
}
/* ISSUE 1608 -- THERE WAS AN `#ifdef HAS_SNPRINTF` ARM HERE. IT IS GONE, AND THIS
 * COMMENT IS WHAT IT LEFT BEHIND.
 *
 * WHAT IT WAS: a second definition of my_snprintf() that called vsnprintf() and popped a
 * modal Tcl alert on truncation. `#else` selected the hand-rolled formatter below.
 *
 * IT HAS NEVER COMPILED ON ANY PLATFORM. `HAS_SNPRINTF` is defined nowhere in this tree
 * -- not in config.h, not in config.h.in, not in XSchemWin/config.h, not in scconfig (which
 * registers a libs/snprintf probe that hooks.c never require()s), not on any command line.
 * Five independent proofs, four inherited from issue 1606 and the fifth behavioural: the
 * macro is absent from every config; `nm -S src/util.o` shows one my_snprintf; `nm -u
 * src/util.o` lists no vsnprintf; scheduler.c's own `"HAS_SNPRINTF=%s"` line handed `%s`
 * whatever integer the macro would be; and `xschem globals` prints `HAS_DUP2=1`,
 * `HAS_POPEN=1`, `HAS_CAIRO=1` and NO `HAS_SNPRINTF=` line at all. That scheduler.c line
 * was deleted with this arm. Deleting changed not one compiled byte.
 *
 * WHY ENABLING IT WAS NEVER SAFE, which is the part worth keeping. THE TWO ARMS' RETURN
 * VALUES MEAN DIFFERENT THINGS: the arm below returns bytes WRITTEN, vsnprintf() returns
 * bytes that WOULD HAVE BEEN written. Five live sites consume that return as a length --
 * my_itoa() and dtoa() here, dtoa_prec() in editprop.c (all three assign it to
 * xctx->tok_size, which many sites in actions.c read as a length), plus two accumulators:
 * publish_net_hilight_styles_to_tcl() in hilight.c does `off += my_snprintf(s + off, sz -
 * off, ...)`, so under vsnprintf semantics `off` passes `sz`, `sz - off` is a size_t and
 * wraps to ~2^64, and the "safe" arm then writes unbounded; and the @@pin expansion in
 * translate() (token.c) advances result_pos past the data so the next STR_ALLOC sizes from
 * a wrong offset. Two further defects sit INSIDE the arm and are themselves evidence
 * nobody ever built it: `size_of_print >= size` compared an int against a size_t, so a
 * vsnprintf error return of -1 promoted to a huge size_t and fired the alert; and the
 * alert's `%d` was handed a size_t.
 *
 * AND THE `#ifdef` WAS ITSELF THE HAZARD. See log_action() above in this file: the same
 * `#ifdef HAS_SNPRINTF` / vsnprintf-versus-vsprintf pair, the unbounded arm the only one
 * ever compiled, and a 4971-byte Tk menu `-command` script that aborted the editor on a
 * click with an unsaved schematic in it. "The `#ifdef` read as protection and was
 * decoration." Measured at 91bb1bd7: `-DHAS_SNPRINTF=` (the natural spelling for an
 * scconfig feature flag) was a COMPILE ERROR at scheduler.c's line, while
 * `-DHAS_SNPRINTF=1` COMPILED CLEAN under -Wall and would have crashed at runtime. So the
 * arm was not a dormant portability seam; it was a switch nobody could safely throw, and
 * leaving it in place preserved the trap rather than the information. This comment
 * preserves the information.
 *
 * If a platform ever genuinely needs vsnprintf(), the work is the five return-value
 * consumers above, not a #ifdef.
 * See doc/claude/issues/1608-my-snprintf-writes-into-two-fixed-50-byte-buffers-and-checks-the-bound-afterwards.md */

/* ISSUE 1608 -- THE SPEC GATE. Every conversion spec my_snprintf() extracts from its
 * format string passes through here BEFORE it is copied into nfmt[] and handed to
 * sprintf(). It answers one question: can this spec be executed without writing outside
 * nfmt[] or nstr[]? Three guards, and each is separately removable so each has its own
 * reddening row in tests/headless/test_snprintf_fmt_1608.tcl (rows G1, G2, G3, G4, G6, G7,
 * G12 and G13; the fence map at the head of that file lists which removal reddens which):
 *
 * GUARD 1 (`len >= nfmtsize`) -- covers mechanisms (A) AND (B) TOGETHER, DELIBERATELY.
 *   (A) is `strncpy(nfmt, fmt, l)`; (B) is `nfmt[l] = '\0'`. The span fmt..f holds exactly
 *   l non-NUL bytes, so strncpy writes exactly l bytes and pads nothing. With nfmt[50]:
 *   l <= 49 is safe; l == 50 fills the array and then (B) stores the NUL at index 50, ONE
 *   BYTE PAST, SILENTLY -- a plain array store is not fortified. Driven at 91bb1bd7,
 *   `--rcfile "%<48 dashes>d"` returned rc 1 and printed `cannot find ` followed by a
 *   formatted integer. ⚠ NO SUCH INTEGER IS QUOTED HERE, DELIBERATELY: it is
 *   `va_arg(args, int)` on a vararg nobody pushed, i.e. stack garbage that moves with the
 *   environment block. Two crews drove it on separate from-scratch 91bb1bd7 builds and no two
 *   of their runs agreed on the integer; an earlier version of this comment quoted three of
 *   them anyway, in this same paragraph, which is the second half of named limit L9 -- a figure
 *   the instrument cannot reproduce is not a measurement. What reproduces exactly is the SHAPE
 *   -- spec length 49 and 50 both give rc 1 with a
 *   formatted number in place of the file name, and length 51 or more gives rc 134
 *   `*** buffer overflow detected ***`, because l >= 51 makes __strncpy_chk abort first. So
 *   (B)'s threshold is the LOWER one and one guard at
 *   `len >= 50` stops both, with no value of l where one fires and the other does not.
 *   Two guards on one path would mean NEITHER had a row that reddens on its own removal,
 *   which is why this is one guard and why that is written down here (issue 1606 lost a
 *   whole fencing plan to exactly that).
 *
 * GUARD 2 (the whitelist) -- the spec body may hold only flags `- + space #`, digits, and
 *   `.`, plus the length modifiers `l` and `h`, which live callers in scheduler.c use. EVERY OTHER
 *   CHARACTER IS REFUSED, and it is a whitelist rather than a blacklist because a digit
 *   scan silently trusts what it does not recognise. What that closes, all driven at
 *   91bb1bd7 through `--rcfile` and through a .sch `font=` attribute:
 *     `%n`  -- `%n` ALONE survives the scanner because `n` is not a conversion terminator,
 *              but `%nd` IS a spec: it was strncpy'd into nfmt[], a WRITABLE STACK ARRAY,
 *              and handed to sprintf. `*** %n in writable segments detected ***`, rc 134 --
 *              i.e. an ATTEMPTED ARBITRARY WRITE whose only obstacle was glibc's
 *              PRINTF_FORTIFY refusal of %n in a non-read-only format. Libc hardening on
 *              one platform, not a property of this code. Note it is a 3-character spec
 *              producing no output, so it passes GUARD 3 and every arithmetic bound.
 *     `L`   -- `%Lf` is long double, and LDBL_MAX reaches ~1.19e4932: `%.0Lf` of LDBL_MAX
 *              measures 4933 characters against GUARD 3's estimate of 320. It also
 *              mis-fetches (the arm does va_arg(args, double)), so `font=%.0Lf` exported
 *              `font-family:nan` from 10 uninitialised stack bytes. `q`, `z`, `j` and `t`
 *              go with it: all reachable, all returning garbage, none implemented.
 *     `*`   -- the width comes from a vararg this function never pushed, so it is stack
 *              garbage; 5 of 7 environments did not even abort. Unfetchable by design here.
 *     `'`   -- thousands grouping. Dormant only because nothing in src/ calls setlocale, so
 *              LC_NUMERIC stays "C". MEASURED, against a locale built with
 *              `localedef -i en_US -f UTF-8`: `%'.0f` of -DBL_MAX is 412 characters
 *              (1 sign + 309 digits + 102 separators), `%'.6f` is 419 and `%'.180f` is 593 --
 *              all past GUARD 3's estimate of 320. ⚠ The figure 419 belongs to `%'.6f`, not
 *              to `%'.0f`: an earlier version of this comment carried it on the `%'.0f` line,
 *              taken from a receipt that had DERIVED it ("it would be 419") rather than driven
 *              it. Upgrading a derivation into a measurement is what issue 1606's adjudications
 *              C5 and C7 forbid, so the three numbers above are driven and the arithmetic that
 *              agrees with the first is written out next to it.
 *   `l` and `h` are permitted because refusing them would change what LIVE CALLERS IN
 *   scheduler.c print -- `%hu` in the first-selection getter, `%ld` in the XMaxRequestSize and
 *   XExtendedMaxRequestSize getters and `%lu` in the window-id getter -- and their widest output
 *   is 20 characters, far inside GUARD 3. ⚠ NO TOTAL IS QUOTED (named limit L9 of the suite):
 *   an earlier version said "three live callers" and then itemised four, having counted a `%ld`
 *   that is inside a comment. The spellings are the substance and are what row G5 drives; a
 *   grep over src/ is how a reader finds the sites, and its number is not this sentence's to
 *   assert. They used to MIS-FETCH -- the arm did va_arg(args, int) for every spec and sprintf
 *   then read 8 bytes for `%ld`. That was issue 1609, and it is fixed: see
 *   MY_SNPRINTF_FETCH_GUARD below.
 *
 * GUARD 2b (`if(nmod) return 0;`) -- AT MOST ONE length modifier, added by issue 1609. GUARD 2
 *   above is a PER-CHARACTER whitelist, so on its own it cannot see a repetition: before this
 *   guard `%lld`, `%llu`, `%llx`, `%hhd`, `%hhu`, `%lhd`, `%hld`, `%llld` and `%hhhhd` were all
 *   ACCEPTED, which is a gap against GUARD 2's own stated intent -- issue 1608's own
 *   adjudications listed `hh` among what it meant to stop. Driven at 9fa31dd0 against the
 *   tree's own util.o: `%llld` reached glibc and came back as the literal text `%ld`, with no
 *   number in it at all. `ll` is REFUSED AND NOT IMPLEMENTED because this tree is C89 and C89
 *   has no `long long`; under `./configure --debug` (which asks gcc for -std=c89 -pedantic)
 *   writing one is a diagnostic. It is deliberately ONE guard covering both the repeated and
 *   the mixed case: two guards on one path would mean neither had a row that reddens on its own
 *   removal (issue 1606 lost a whole fencing plan to exactly that). Rows M4 and M5 of
 *   tests/headless/test_snprintf_fmt_1608.tcl are the pair, and M7 is the row that keeps `ll`
 *   refused rather than implemented. No live caller carries a repeated modifier.
 *
 * GUARD 3 (`max + 320 < nstrsize`) -- bounds mechanism (C), the `sprintf(nstr, nfmt, i)`
 *   output. A spec can carry only two decimal numbers, a field width and a precision, and
 *   the output is at most max(width, 311 + precision): measured on this glibc at 91bb1bd7,
 *   `sprintf("%f", -DBL_MAX)` is 317 = 1 sign + 309 integer digits + 1 point + the default
 *   precision 6, and `sprintf("%.200f", -DBL_MAX)` is 511 = 311 + 200. Width and precision
 *   never add, because the output is the max of the two. So "largest digit run in the spec,
 *   plus 320" over-estimates every conversion GUARD 2 lets through -- ONE loose estimate
 *   rather than per-arm casework, because issue 1606 shipped a hand-derived per-branch
 *   bound and gcc found a branch it did not cover. ⚠ AND BECAUSE IT IS AN OVER-ESTIMATE IT
 *   REFUSES SOME SPECS THAT WOULD HAVE FIT, which is a property of the estimate and not of the
 *   scratch: `%.192f` is refused because 192 + 320 is 512 and the test is `< 512`, while
 *   `sprintf("%.192f", -DBL_MAX)` measures 503 characters and nstr[512] holds it comfortably.
 *   Row G6 drives it and says which of the two reasons applies to which case; row G7 drives
 *   `%.191f` (502 characters) and says the looseness costs no live caller anything.
 *   The accumulator is capped at 1000000 so a fifty-digit width cannot wrap a size_t; a
 *   capped run refuses, which is the safe direction, and row G13 is the row that reddens if
 *   the cap goes -- without it `%18446744073709551616d` wraps the accumulator to 0, passes
 *   this guard, and makes my_snprintf return (size_t)-1, which five live sites consume as a
 *   length. The widest spec any live caller has is `%.17g` (17 + 320 = 337), so
 *   MY_SNPRINTF_NSTR = 512 accepts every live spec and every precision up to 191. 512 is a
 *   judgement, not a measurement: 338 is the measured floor.
 *
 * THE `sprintf(nstr, nfmt, <value>)` CALLS BELOW ARE THE DELIBERATE NON-LITERAL FORMATS IN
 * THIS TREE, and `-Wformat-nonliteral` names them (this file's, plus draw.c's, which are issue
 * 1606's class). ⚠ NO NUMBER OF SITES IS WRITTEN HERE: an earlier revision said "three" and
 * issue 1609 made it wrong the same week, by splitting this arm's single call into one per
 * argument type. The two permitted SHAPES are what W1 matches, and W1's own detail line reports
 * the diagnostic total so nobody has to write it down. They are why row W1 of
 * tests/headless/test_snprintf_fmt_1608.tcl
 * asserts that no diagnostic falls on a line spelling `my_snprintf(`, and permits exactly
 * these two shapes by their text, rather than asserting zero diagnostics tree-wide: the clean
 * tree is NOT at zero, and every diagnostic it does emit is at one of those two shapes. A
 * tree-wide zero would need a real `#pragma GCC diagnostic` at every one of them, and THIS
 * TREE HAS NO `#pragma` DIRECTIVE ANYWHERE: `/usr/bin/grep -rln '#pragma' src/` names this
 * file and nothing else, and the hit in this file is this sentence. ⚠ NO COUNT IS QUOTED
 * HERE, AND THAT IS DELIBERATE -- see named limit L9 of the suite. The grep reads the file
 * this sentence lives in, so any number written down here is a hostage to how the sentence
 * happens to be laid out, and the same claim shipped wrong twice on exactly that: `-rc`
 * counts LINES, and a rewrite spread the word `#pragma` over three lines of itself. State the
 * claim, let the reader run `-rln`, and let a row assert anything that has to be a number.
 * 1608 is not the issue that should introduce a real pragma at draw.c's sites. This gate is
 * what makes these three safe.
 *
 * WHY NOT snprintf(). C89 has no snprintf and that is the entire reason this function
 * exists; under `./configure --debug` (which asks gcc for -std=c89 -pedantic) snprintf is
 * not even declared in this include environment. The bound has to be arithmetic.
 * Derivations and the driven figures: doc/claude/issue_1608_batch/receipts/B-bound-shape.md
 * and Bv-refute.md. */
#define MY_SNPRINTF_NSTR 512

static int my_snprintf_spec_ok(const char *spec, size_t len, size_t nfmtsize, size_t nstrsize,
                               int *mod)
{
  size_t i, run, max = 0;
  int nmod = 0;

  if(mod) *mod = 0;
  if(len >= nfmtsize) return 0;                        /* GUARD 1: (A) and (B) together */
  /* spec[0] is '%' and spec[len-1] is the conversion letter; scan what lies between */
  for(i = 1; i + 1 < len; i++) {
    char c = spec[i];
    if(c >= '0' && c <= '9') {
      run = 0;
      while(i + 1 < len && spec[i] >= '0' && spec[i] <= '9') {
        if(run < 1000000) run = run * 10 + (size_t)(spec[i] - '0');
        i++;
      }
      if(run > max) max = run;
      i--;
    }
    else if(c == '-' || c == '+' || c == ' ' || c == '#' || c == '.') continue;
    else if(c == 'l' || c == 'h') {                    /* GUARD 2: the only two permitted */
      if(nmod) return 0;                               /* GUARD 2b: AT MOST ONE, see 1609 */
      nmod = 1;
      if(mod) *mod = c;                                /* 'l' or 'h', for the 1609 fetch */
      continue;
    }
    else return 0;                                     /* GUARD 2: whitelist, not blacklist */
  }
  return max + 320 < nstrsize;                         /* GUARD 3: (C) */
}

/*
   this is a replacement for snprintf(), **however** it implements only
   the bare minimum set of formatting used by XSCHEM
*/
size_t my_snprintf(char *string, size_t size, const char *format, ...)
{
  va_list args;
  const char *f, *fmt = NULL, *prev;
  int overflow, format_spec;
  size_t l, n = 0;

  va_start(args, format);

  /* fprintf(errfp, "my_snprintf(): size=%d, format=%s\n", size, format); */
  prev = format;
  format_spec = 0;
  overflow = 0;
  for(f = format; *f; f++) {
    if(*f == '%') {
      format_spec = 1;
      fmt = f;
    }
    if(*f == 's' && format_spec) {
      char *sptr;
      sptr = va_arg(args, char *);
      l = fmt - prev;
      if(n+l >= size) {                 /* 1608 (D): see MY_SNPRINTF_PREFIX_GUARD below */
        overflow = 1;
        if(n < size) string[n] = '\0';
        break;
      }
      memcpy(string + n, prev, l);
      string[n+l] = '\0';
      n += l;
      l = strlen(sptr);
      if(n+l+1 > size) {
        overflow = 1;
        break;
      }
      memcpy(string + n, sptr, l+1);
      n += l;
      format_spec = 0;
      prev = f + 1;
    }
    else if(format_spec && (*f == 'd' || *f == 'x' || *f == 'c' || *f == 'u') ) {
      char nfmt[50], nstr[MY_SNPRINTF_NSTR];
      int i = 0, nlen, refuse, mod = 0;
      long lv = 0;
      unsigned long ulv = 0;
      l = f - fmt+1;
      refuse = !my_snprintf_spec_ok(fmt, l, sizeof(nfmt), sizeof(nstr), &mod);   /* 1608 */
      /* ISSUE 1609: FETCH BY THE SPEC'S OWN LENGTH MODIFIER, and hand sprintf() an argument
       * of the type its format asks for. `c` is deliberately NOT in either l branch and
       * neither branch may ever name it -- see MY_SNPRINTF_FETCH_GUARD below. The gate runs
       * FIRST because it is what decides `mod`; on a refusal the value fetched here is never
       * used, because the refusal breaks out below. */
      if(mod == 'l' && *f == 'd') lv = va_arg(args, long);
      else if(mod == 'l' && (*f == 'u' || *f == 'x')) ulv = va_arg(args, unsigned long);
      else i = va_arg(args, int);
      if(!refuse) {
        strncpy(nfmt, fmt, l);
        nfmt[l] = '\0';
      }
      l = fmt - prev;
      if(n+l >= size) {                 /* 1608 (D): see MY_SNPRINTF_PREFIX_GUARD below */
        overflow = 1;
        if(n < size) string[n] = '\0';
        break;
      }
      memcpy(string + n, prev, l);
      string[n+l] = '\0';
      n += l;
      if(refuse) { overflow = 1; break; }    /* 1608: AFTER the prefix write, never before */
      /* ISSUE 1609: the same three-way split as the fetch above, because `"%d"` handed a
       * `long` is exactly as wrong as `"%ld"` handed an `int`. */
      if(mod == 'l' && *f == 'd') nlen = sprintf(nstr, nfmt, lv);
      else if(mod == 'l' && (*f == 'u' || *f == 'x')) nlen = sprintf(nstr, nfmt, ulv);
      else nlen = sprintf(nstr, nfmt, i);
      if(nlen < 0) { overflow = 1; break; }   /* 1612: see MY_SNPRINTF_NEG_GUARD below */
      if(n + nlen + 1 > size) {
        overflow = 1;
        break;
      }
      memcpy(string +n, nstr, nlen+1);
      n += nlen;
      format_spec = 0;
      prev = f + 1;
    }
    else if(format_spec && (*f == 'p') ) {
      char nfmt[50], nstr[MY_SNPRINTF_NSTR];
      void *i;
      int  nlen, refuse;
      i = va_arg(args, void *);
      l = f - fmt+1;
      refuse = !my_snprintf_spec_ok(fmt, l, sizeof(nfmt), sizeof(nstr), NULL);   /* 1608 */
      if(!refuse) {
        strncpy(nfmt, fmt, l);
        nfmt[l] = '\0';
      }
      l = fmt - prev;
      if(n+l >= size) {                 /* 1608 (D): see MY_SNPRINTF_PREFIX_GUARD below */
        overflow = 1;
        if(n < size) string[n] = '\0';
        break;
      }
      memcpy(string + n, prev, l);
      string[n+l] = '\0';
      n += l;
      if(refuse) { overflow = 1; break; }    /* 1608: AFTER the prefix write, never before */
      nlen = sprintf(nstr, nfmt, i);
      if(nlen < 0) { overflow = 1; break; }   /* 1612: see MY_SNPRINTF_NEG_GUARD below */
      if(n + nlen + 1 > size) {
        overflow = 1;
        break;
      }
      memcpy(string +n, nstr, nlen+1);
      n += nlen;
      format_spec = 0;
      prev = f + 1;
    }
    else if(format_spec && (*f == 'g' || *f == 'e' || *f == 'f')) {
      char nfmt[50], nstr[MY_SNPRINTF_NSTR];
      double i;
      int nlen, refuse;
      i = va_arg(args, double);
      l = f - fmt+1;
      refuse = !my_snprintf_spec_ok(fmt, l, sizeof(nfmt), sizeof(nstr), NULL);   /* 1608 */
      if(!refuse) {
        strncpy(nfmt, fmt, l);
        nfmt[l] = '\0';
      }
      l = fmt - prev;
      if(n+l >= size) {                 /* 1608 (D): see MY_SNPRINTF_PREFIX_GUARD below */
        overflow = 1;
        if(n < size) string[n] = '\0';
        break;
      }
      memcpy(string + n, prev, l);
      string[n+l] = '\0';
      n += l;
      if(refuse) { overflow = 1; break; }    /* 1608: AFTER the prefix write, never before */
      nlen = sprintf(nstr, nfmt, i);
      if(nlen < 0) { overflow = 1; break; }   /* 1612: see MY_SNPRINTF_NEG_GUARD below */
      if(n + nlen + 1 > size) {
        overflow = 1;
        break;
      }
      memcpy(string +n, nstr, nlen+1);
      n += nlen;
      format_spec = 0;
      prev = f + 1;
    }
  }
  l = f - prev;
  if(!overflow && n+l+1 <= size) {
    memcpy(string + n, prev, l+1);
    n += l;
  } else {
    dbg(1, "my_snprintf(): overflow, target size=%d, format=%s\n", size, format);
  }

  va_end(args);
  /* fprintf(errfp, "my_snprintf(): returning: |%s|\n", string); */
  return n;
}
/* MY_SNPRINTF_NEG_GUARD -- ISSUE 1612. `sprintf` MAY RETURN NEGATIVE, AND ONE -1 REACHED
 * SIZE_MAX.
 *
 * All three arms above do `nlen = sprintf(nstr, nfmt, <value>);` and then test
 * `n + nlen + 1 > size`. `nlen` is an int and C permits sprintf to return a negative value on
 * an output error. With nlen == -1 that bound becomes `n > size`, which PASSES, and the
 * `n += nlen` below it DECREMENTS n -- and n is a size_t, so from n == 0 it wraps to SIZE_MAX.
 *
 * Driven at 399341ff, each in its own process, with `%lc` of a byte >= 128, where this glibc
 * returns -1 and sets errno to EILSEQ (checked against a plain-sprintf control):
 *   "[%lc]"    returned 1 and output `]`            -- the prefix `[` overwritten
 *   "%lc"      returned 18446744073709551615        -- (size_t)-1, and the log_action comment
 *                                                      above records FIVE live sites consuming
 *                                                      this return as a length
 *   "%lcTAIL"  put the tail memcpy at string + SIZE_MAX, i.e. ONE BYTE BEFORE the caller's
 *              buffer, rc 0, silent -- `string` is a pointer parameter so _FORTIFY_SOURCE
 *              cannot size it, the same mechanism as (D) below
 *
 * GUARD 3 does not cover this: it bounds what the SPEC can ask for, not what sprintf REPORTS.
 *
 * WHERE THE GUARD SITS, and it matters. After the sprintf and BEFORE the bound, but also after
 * the prefix write -- issue 1608's J3 established by driving it that a refusal breaking earlier
 * leaves the destination entirely unwritten and the caller reads uninitialised memory. Breaking
 * here means `n` still holds the prefix length and `string` is NUL-terminated, so the function
 * returns an honest short length. It can no longer return (size_t)-1 from this path, which was
 * open question 3 of the issue.
 *
 * ⚠ NOT REACHABLE TODAY, and issue 1609's fix is what keeps it that way: `%lc` is deliberately
 * kept on the `int` fetch, so the tempting shortcut of normalising every integer spec to carry
 * `l` -- which would have turned all eighteen live `%c` into `%lc` -- was not taken. One of
 * those eighteen is draw.c's `"%s[%c]"` of gr->unitx_suffix, which is val[0] of a graph
 * rectangle's `unitx=` attribute OUT OF A .sch FILE. Row M6 of
 * tests/headless/test_snprintf_fmt_1608.tcl fences that boundary; the rows for this guard fence
 * the consequence if it is ever crossed.
 *
 * ⚠ ONE MECHANISM, NOT TWO. Refusing `%lc` in GUARD 2's whitelist as well was considered and
 * NOT done: it would be a second guard on the same path, and per CLAUDE.md two guards on one
 * path means neither has a row that reddens on its own removal -- which cost the 1606 batch a
 * whole fencing plan. This guard is also the general one: it catches any encoding error on any
 * conversion, where a `%lc` refusal would catch one spelling.
 *
 * ⚠ THE errno READING IS glibc's. C permits a negative return "on an encoding error" without
 * fixing the mechanism, so the TRIGGER measured here is glibc-specific while the UNCHECKED
 * RETURN is a defect on every platform. Do not read the driven figures above as the standard's.
 * See doc/claude/issues/1612-my-snprintf-never-checks-sprintfs-negative-return-and-drives-its-length-to-size-max.md */

/* MY_SNPRINTF_PREFIX_GUARD -- ISSUE 1608 (D), AND WHY THE SPEC REFUSAL FALLS THROUGH IT.
 *
 * (D) THE OFF-BY-ONE. Each of the four arms above writes the literal run preceding the
 * conversion as `memcpy(string + n, prev, l); string[n+l] = '\0';` -- that is n+l+1 bytes,
 * so it needs n+l < size. The guard read `if(n+l > size)`, so at n+l == size it PASSED and
 * `string[size]` was written: one byte past THE CALLER'S buffer, on all four arms. `string`
 * is a pointer parameter, so _FORTIFY_SOURCE cannot size it and emits no check -- THIS ONE
 * IS SILENT. Driven at 91bb1bd7: svgdraw.c's svg_font_family is char[80], and a text
 * object whose `font=` value is an 80-character LITERAL RUN FOLLOWED BY A CONVERSION SPEC --
 * `<80 chars>%d`, so 82 characters in all -- emitted an 80-character font-family, i.e. its NUL
 * landed at index 80, outside the array. rc 0, no signal, no message. It is `>=` now, which
 * also makes `size == 0` safe (it used to write string[0]).
 * ⚠ IT IS THE RUN BEFORE THE `%`, NOT THE LENGTH OF THE VALUE, and an earlier revision of this
 * sentence said "a `font=` value of exactly 80 characters". That is refuted: re-driven on a
 * from-scratch build of 91bb1bd7, a plain 80-character `font=` value emits NO font-family
 * attribute at all, because with no conversion in the format the tail copy is the only writer
 * on the path and it skips a run that does not fit. Only a conversion arm reaches the store
 * above, so only `l = fmt - prev == size` can trigger it.
 *
 * WHAT THE REFUSAL MUST NOT DO, measured on a tree that did it. The spec gate has to run
 * before strncpy() -- that is what it guards -- but a `break` there would leave the
 * caller's buffer ENTIRELY UNWRITTEN, which is not this function's overflow shape. The
 * existing overflow path (`n + nlen + 1 > size`) breaks AFTER the prefix write, so
 * string[n] is always '\0' and the caller gets the prefix accumulated so far. A version
 * that broke before it was built and driven: a planted caller printed
 * `|/tmp/claude-1000/-ho|` out of uninitialised stack, and the live `--rcfile zz%.192f`
 * returned RC 0 HAVING SILENTLY SOURCED A DIFFERENT RC FILE instead of reporting `cannot
 * find zz`. Hence the `refuse` flag: compute the verdict before strncpy, skip strncpy,
 * fall through the prefix write, THEN break. With that ordering a refusal takes exactly the
 * path the existing overflow already takes, so it is not a new user-visible shape and
 * needed no ruling.
 *
 * ⚠ `refuse` THEREFORE DOES TWO SEPARABLE THINGS, AND THE `if(!refuse)` WRAPPER ROUND THE
 * strncpy IS THE HALF THAT STOPS THE WRITE. The other half -- the `break` -- is the half that
 * shortens the result. Deleting the wrapper alone leaves the break in place, so the return
 * value and the caller's buffer are unchanged and ONLY the out-of-bounds write comes back:
 * exactly the pre-1608 shape, since the strncpy was unconditional at 91bb1bd7. It is also the
 * most plausible refactor there is -- "we break right after, so the copy is harmless" -- and it
 * was measured to be invisible to every row in the suite in two of the three gated arms, with
 * 51- and 60-character specs dying `*** buffer overflow detected ***` while the suite reported
 * ALL PASS. Row G1 covers this wrapper in the d/x/c/u arm and Row G15 covers it in the `p` and
 * g/e/f arms, each by a 51-character spec: one past nfmt[50], where __strncpy_chk aborts,
 * rather than at 50, where the array store goes one byte past and nothing complains. Do not
 * fold the wrapper away.
 *
 * The refusal on the (D) guard NUL-terminates at string[n] rather than truncating the run,
 * because dropping the conversion and everything after it -- keeping the prefix already
 * written -- is this function's own established idiom, and it leaves the return value n
 * unchanged. It replaces an out-of-bounds write with an empty-or-short string, never with
 * an unwritten buffer. Row G14 is the row that reddens if those four `if(n < size)
 * string[n] = '\0'` writes go: without them `my_snprintf(u, 2, "abcd%d", 7)` returns 0 having
 * written NOTHING, and the caller reads an uninitialised buffer. ⚠ One shape of that is still
 * open and is NOT this line's business: a format with no conversion AT ALL that does not fit
 * -- `my_snprintf(u, 2, "abcd")` -- still leaves the destination untouched, because the tail
 * copy is the only writer on that path. Named as still open in issue 1608 and as named limit
 * L8 of the suite.
 *
 * The four arms now set `overflow = 1` uniformly here. Two of them used to `break` bare.
 * That was provably inconsequential -- at break time n + (fmt-prev) >= size while the tail
 * test uses l = f-prev >= fmt-prev with the same n, so `n+l+1 <= size` is false on every
 * such path and the tail copy was skipped regardless -- but it was a trap if the arithmetic
 * ever moved, and these are the lines that just moved. That uniformity is the one change in
 * this block with NO row, and deliberately: it is behaviourally dead by the proof just given,
 * so no removal of it can change an observable and no row could redden on one.
 * Rows G8, G9 and G14 of tests/headless/test_snprintf_fmt_1608.tcl fence the rest: G8 the
 * canary at index `size`, G9 the refusal's ordering, G14 the refusal's NUL write. */

/* MY_SNPRINTF_FETCH_GUARD -- ISSUE 1609: THE ARM FETCHED EVERY ARGUMENT AS AN `int` AND THEN
 * TOLD sprintf TO READ EIGHT BYTES.
 *
 * WHAT WAS WRONG. `d x c u` share one arm, and it did `i = va_arg(args, int)` whatever the spec
 * said. For `%ld` that is a 4-byte read of an 8-byte argument, and then `sprintf(nstr, "%ld", i)`
 * hands an `int` to a conversion that reads 8 bytes back out. Both halves are wrong and they
 * used to cancel. They cancel because of GCC'S INSTRUCTION SELECTION, not because of the ABI:
 * the shipped util.o carried `mov 0x10(%rsp),%r8d` immediately before `call __sprintf_chk`, at
 * -O0, -O1, -O2, -O3 and -Os, and a 32-bit register write zeroes the upper 32 bits. So the
 * truncated value round-tripped AS AN UNSIGNED 32-BIT QUANTITY and the two halves agreed on
 * exactly [0, 2^32) and nowhere else.
 *
 * ⚠ AND THE ABI SAYS THE OPPOSITE OF "IT IS CORRECT BY THE SLOT LAYOUT". The x86-64 psABI,
 * §3.2.3 Parameter Passing, verbatim: "When a value of a type of class INTEGER is returned or
 * passed in a register or on the stack, the excess bits that would not be present in the memory
 * representation of the type ... are unspecified", with the footnote "That is, the consumer side
 * of those values needs to extend them or use short form instruction variants." `sprintf`
 * reading 8 bytes for `%ld` IS that consumer side, so nothing in the ABI guaranteed this worked
 * even here, and a different compiler or a future gcc is free to stop making it work. That is a
 * stronger reason to fix it than any portability argument.
 *
 * THE FIX: FETCH BY THE SPEC'S OWN LENGTH MODIFIER. `my_snprintf_spec_ok()` reports the one
 * permitted modifier through `*mod`, and the arm then fetches a `long` for `%ld`, an
 * `unsigned long` for `%lu` and `%lx`, and an `int` for everything else -- and branches the
 * `sprintf` call the same way, because `"%d"` handed a `long` is exactly as wrong as `"%ld"`
 * handed an `int`. Driven, with a plain-`sprintf` control for each value: `%ld` of 2^32+42 was
 * `42` and is `4294967338`; of -1 was `4294967295` and is `-1`; `%lx` of 0x1234567890AB was
 * `567890ab` and is `1234567890ab`; and every value inside [0, 2^32), which is every value any
 * live caller can produce, is BYTE-IDENTICAL to what it printed before. Rows M1, M2 and M3.
 *
 * WHY NOT REFUSE `l` AND CAST AT THE CALL SITES. Because the callers are already policed and
 * this function is not. util.h declares my_snprintf with `format(printf,3,4)`, and compiling
 * every .c file under src/ with `-Wformat -Wformat-nonliteral` finds NO argument-type mismatch
 * at any call
 * site -- while an anti-vacuity probe confirms gcc catches both a `long` handed to `%d` and an
 * `int` handed to `%ld`. So the only type mismatch in the program was the one inside here, and
 * hand-written `(int)` casts at the call sites would have satisfied gcc and converted a
 * diagnosable bug into an undiagnosable one.
 *
 * WHY TWO FETCHES AND NOT ONE. `%ld` wants a `long` and `%lu`/`%lx` want an `unsigned long`.
 * ⚠ THIS IS A TYPE-COMPATIBILITY REQUIREMENT, NOT AN OUTPUT ONE, AND THE DIFFERENCE MATTERS TO
 * ANYONE FENCING IT. Driven: on this ABI a signed and an unsigned fetch of the same pushed
 * argument produce byte-identical text for `%lu` and `%lx`, because both read the same eight
 * bytes and both conversions reinterpret them -- so NO behavioural row can tell the two
 * spellings apart, and row M8 asserts the `unsigned long` spelling over the source text for
 * that reason. The requirement is the standard's: `va_arg` with a type that is not compatible
 * with the argument's promoted type is undefined behaviour, excepting only a signed/unsigned
 * pair "and the value is representable in both types" -- which a full-range `unsigned long` is
 * not. Fetching by signedness as well as by width needs no exception at all.
 *
 * WHY `c` IS NOT IN EITHER WIDE BRANCH, AND WHY NOTHING IS NORMALISED. `%lc` is `wint_t`, which
 * is 4 bytes on glibc and promotes to `int` on Windows, so the `int` fetch was already the right
 * width for it. And the shortcut that would have made this a one-liner -- normalise every
 * integer spec to carry `l` so one va_arg/sprintf pair serves the whole arm -- would turn every
 * live `%c` in the tree into `%lc`, and `%lc` of a byte with no multibyte representation makes
 * glibc's sprintf return -1, which this function never checks: that is ISSUE 1612, and one of
 * the tree's `%c` sites is fed a graph rectangle's `unitx=` attribute out of a .sch FILE, so the
 * shortcut would have converted an unreachable defect into a file-borne one. Row M6 drives that
 * boundary and row M8 asserts the absence over the text. ⚠ The routing itself is NOT
 * behaviourally observable here, measured by sabotage: `va_arg` advances the same one eight-byte
 * slot for `int` and for `long`, and glibc reads four bytes for `%lc` whatever was pushed, so
 * with `c` deliberately added to the `long` branch `%lc` printed the identical character and
 * EVERY row in the suite stayed green except M8. That is why M8 is a source-text row.
 *
 * OTHER TARGETS, AND WHICH OF THESE SENTENCES IS A MEASUREMENT. Everything above is x86-64 LP64
 * gcc 15.2.0, driven. Win64 is LLP64: `long` is 4 bytes there, `va_arg(args, int)` was the right
 * width, and there was no defect on that target at all. On a big-endian LP64 target a 4-byte
 * read at an 8-byte slot's address takes the HIGH half, so step one is not truncation but the
 * wrong half outright and every value misprints -- that one is a DERIVATION from endianness;
 * there is no such target here to drive it on. Nothing is claimed about aarch64: its W-register
 * writes zero-extend architecturally and these arguments are register-passed, so it is the same
 * accident as x86-64's, and there is no aarch64 toolchain or emulator here either way.
 *
 * Measurements, the instruments that produced them, and what could not be measured:
 * doc/claude/issue_1609_batch/receipts/. */
size_t my_strdup2(int id, char **dest, const char *src) /* 20150409 duplicates also empty string  */
{
 size_t len;
 if(*dest == src && src!=NULL)
   dbg(0, "my_strdup2(): WARNING: src == *dest == %p, id=%d\n", src, id);
 if(src!=NULL) {
   len = strlen(src)+1;
   my_realloc(id, dest, len);
   memcpy(*dest, src, len);
   dbg(3,"my_strdup2(%d,): duplicated string %s\n", id, src);
   return len-1;
 } else if(*dest) {
   my_free(_ALLOC_ID_, dest);
   dbg(3,"my_strdup2(%d,): freed destination ptr\n", id);
 }
 return 0;
}
char *my_itoa(int i)
{
  static char s[30];
  size_t n;
  n = my_snprintf(s, S(s), "%d", i);
  if(xctx) xctx->tok_size = n;
  return s;
}
char *dtoa(double i)
{
  static char s[70];
  size_t n;

  n = my_snprintf(s, S(s), "%.8g", i);
  if(xctx) xctx->tok_size = n;
  return s;
}
FILE *my_fopen(const char *f, const char *m)
{
  struct stat buf;
  FILE *fd = NULL;
  int st;

  st = stat(f, &buf);
  if(st) return NULL; /* not existing or error */
#ifdef __unix__
  if(!S_ISREG(buf.st_mode)) return NULL; /* not a regular file/symlink to a regular file */
#else
  /* TBD */
#endif
  fd = fopen(f, m);
  return fd;
}

/* ===========================================================================
 * PATH RESOLUTION -- A FILENAME IS DATA, NEVER SCRIPT (issue 0812)
 * doc/claude/issues/0812-extra-rawfile-substs-the-raw-path-so-a-crafted-filename-executes-tcl.md
 *
 * WHAT THIS REPLACES. Raw-file paths used to be resolved by BUILDING a Tcl
 * script around the filename and evaluating it -- `subst { <file> }` via
 * tclvareval() in save.c's extra_rawfile() (six call sites) and draw.c's
 * node_token_split() (two), and `regsub {^~/} {<path>} {<home>/}` via tcleval()
 * in scheduler.c (four raw-family verbs). In both shapes the path sits INSIDE A
 * BRACE GROUP, so a filename containing `}` closes the group early and the
 * remainder of the name RUNS AS TCL. Measured on this tree with a real file: a
 * raw named
 *     q}; set ::SC_PWNED 1; list {a.raw
 * set the sentinel through `xschem annotate_op`, `xschem raw read/switch/clear`
 * and `xschem raw table_read/vcd_read`; the regsub-shaped payload
 *     x} {y} {z}; set ::SC_PWNED 1; list {a
 * did the same through the `raw_read` / `table_read` / `vcd_read` /
 * `embed_rawfile` verbs; and a graph `node=` field read STRAIGHT OUT OF A .sch
 * fired on a plain `xschem load` + redraw under X. `xschem annotate_op` WITH NO
 * ARGUMENT (the shipped menu entry) fired too, with the payload living in the
 * simulation DIRECTORY name: nobody typed a path.
 *
 * ⚠ WHY THERE IS NO `subst` HERE, IN ANY FORM. The FIRST attempt at this fix
 * (2026-08-25, reverted; kept at doc/claude/evidence/0812-attempt1-reverted.patch.txt)
 * sanitized with `subst -nobackslashes -nocommands` handed a pre-built word
 * list, and its shipped comment said `[` and `]` were therefore literal. THAT
 * IS FALSE. `-nocommands` suppresses only TOP-LEVEL command substitution; a
 * command substitution that occurs inside a VARIABLE ARRAY INDEX --
 * `$a([exec touch /tmp/OWNED])` -- is still evaluated, because a variable
 * reference's index is itself fully substituted, and it is evaluated BEFORE the
 * lookup fails, so the array need not even exist. Re-measured in tclsh 8.6.13:
 *     subst -nobackslashes -nocommands {$a([set ::S 1])}   ->   ::S == 1
 * That is why nothing below calls subst, Tcl_SubstObj, Tcl_ParseVar or
 * Tcl_EvalObjv. The scanner is plain C.
 *
 * THE SAFETY CLAIM MADE HERE, AND IT IS GREP-CHECKABLE: the only Tcl API this
 * file's resolver calls is Tcl_GetVar2Ex(), and the resolver PARSES NOTHING --
 * every byte of the input that is not part of a RECOGNISED, DEFINED variable
 * reference is copied through verbatim -- `{` `}` `[` `]` `;` `\` `(` `)`
 * newline and quote included -- and a variable's VALUE is appended verbatim
 * and never rescanned. That is the whole of it.
 *
 * ⚠ AND HERE IS WHAT THAT CLAIM IS NOT, because an earlier revision of this
 * very block said "Tcl_GetVar2Ex, which is a hash lookup. There is no
 * evaluator in the path" AND THAT WAS FALSE -- the same shape of false safety
 * comment that got attempt 1 reverted. A Tcl variable READ IS AN EVALUATOR
 * WHENEVER A READ TRACE IS ATTACHED TO THE VARIABLE. Measured on this tree
 * (issue 0819):
 *     trace add variable ::trapvar read rtr    ;# rtr does `exec touch ...`
 *     xschem raw read {$trapvar/plain.raw} tran
 *       -> the trace RAN (host file created) and rewrote the resolved path,
 *          and the engine then reported `failed to open file /etc/plain.raw`
 * So the honest statement is: THIS RESOLVER ADDS NO EVALUATOR, and the only
 * evaluator it can still reach is one the user attached to a global with
 * `trace ... read`. NONE SHIPS: all 9 `trace add variable` sites in src/*.tcl
 * are `write` traces, pinned by GUARD3 in test_raw_read_dispatch.tcl. A user's
 * own ~/.xschem/xschemrc is Tcl and could add one; at that point they have
 * already executed their own code, so this is a sharp edge to record, not a
 * hole to close here.
 *
 * WHAT SURVIVES ON PURPOSE. Tcl VARIABLE substitution is load-bearing, not
 * decoration: nine draw.c/callback.c sites hand extra_rawfile() a graph
 * `rawfile=` attribute unsubstituted and the shipped corpus spells it
 * `$netlist_dir/...` (xschem_library/ngspice/autozero_comp.sch,
 * .../solar_panel.sch, xschem_library/examples/cmos_example.sch). Breaking
 * those would be a regression, not a fix.
 *
 * WHAT IS NOT COVERED. This says nothing about any other caller in the tree
 * that still splices a string into a script: the nine remaining
 * `regsub {^~/}` + tcleval() sites are issue 0816 and the tclvareval() brace
 * groups of file-derived strings are issue 0817. Both are open.
 *
 * Checks: GUARD1-GUARD2 / INJ1-INJ17 / ORD1-ORD9 / VAR0-VAR4 / KEY1-KEY3 in
 * tests/headless/test_raw_read_dispatch.tcl, NINJ1-NINJ4 / NVAR1-NVAR2 in
 * tests/headless/test_node_token_split.tcl, Z0 / AINJ1-AINJ4 / AORD1-AORD3 /
 * AKEY1 in tests/headless/test_op_annot.tcl, (EINJ1)/(EINJ2) in
 * tests/headless/test_perform_action_embed_rawfile.tcl.
 * =========================================================================== */

/* The literal answer: the path exactly as given. Used for the no-`$` fast path
 * (where expansion is provably the identity) and for the degenerate inputs.
 * The old code my_strncpy'd a FAILED tclresult() instead, which silently made
 * the filename the EMPTY STRING -- the measured
 * `raw_read(): failed to open file  for reading`, with nothing between the two
 * spaces. Factored out so it has one definition and one meaning. It is NOT
 * called `subst_*` anything: there is no subst here to be a fallback FROM. */
static const char *copy_literal(const char *s, char *dest, int destsize)
{
  my_strncpy(dest, s, (size_t)destsize);
  return dest;
}

/* Append at most `len` bytes of `src` to dest[], truncating at destsize-1 and
 * always leaving dest NUL terminated (my_strncpy semantics: n INCLUDES the
 * NUL). *pos is the write cursor. */
static void append_n(char *dest, int destsize, int *pos, const char *src, int len)
{
  int i;

  for(i = 0; i < len && *pos < destsize - 1; i++) {
    dest[*pos] = src[i];
    (*pos)++;
  }
  dest[*pos] = '\0';
}

/* An UNRESOLVED reference -- an undefined variable, or an array name with no
 * index -- is copied through as the literal text the user wrote (`$name`,
 * `${name}`) and the scan continues. This is the per-variable literal fallback:
 * a file really named `pay$no_such_var.raw` opens under its own name instead of
 * being blanked, and `$netlist_dir/pay$undefined.raw` still resolves its first
 * reference. It has its OWN name (rather than sharing append_n()) so that a
 * sabotage variant can neutralise this one behaviour without touching the
 * common append -- attempt 1's equivalent went red on 131 rows because its
 * fast path shared the callee, which told nobody anything. */
static void append_unresolved_ref(char *dest, int destsize, int *pos, const char *src, int len)
{
  append_n(dest, destsize, pos, src, len);
}

/* [A-Za-z0-9_] -- the body of a Tcl variable name as this scanner recognises
 * it. Deliberately NOT isalnum(): no locale, no sign extension, and the set is
 * visible at the point of use. `(` and `)` are excluded on purpose (see D2 in
 * the issue): no array index is ever parsed here, by either name form. */
static int is_var_name_char(int c)
{
  return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') ||
         (c >= '0' && c <= '9') || c == '_';
}

/* Expand a leading `~/` against home_dir. Pure C -- this is the two-my_snprintf
 * shape the annotate_op branch already used (scheduler.c), lifted here so there
 * is exactly ONE tilde expander instead of a private copy per verb. A leading
 * `~/` is all `regsub {^~/} {...} {...}` ever did, so for every input that does
 * not contain `}` this is byte-identical to what it replaced. `~user/` is NOT
 * expanded -- it never was. */
const char *expand_tilde(const char *s, char *dest, int destsize)
{
  if(destsize <= 0) return dest;
  if(!s) { dest[0] = '\0'; return dest; }
  if(s[0] == '~' && s[1] == '/') {
    my_snprintf(dest, (size_t)destsize, "%s/%s", home_dir, s + 2);
  } else {
    my_strncpy(dest, s, (size_t)destsize);
  }
  return dest;
}

/* TCL VARIABLE EXPANSION WITH NO EVALUATOR IN IT.
 *
 * A byte scanner. It recognises exactly two spellings of a variable reference
 * and copies EVERYTHING ELSE literally:
 *
 *   ${NAME}   NAME must be non-empty and must contain no `(` and no `)`; it is
 *             taken literally and never rescanned. A missing `}` means the `$`
 *             is just a `$`.
 *   $NAME     NAME is a run of [A-Za-z0-9_], with `::` separators accepted
 *             between runs (so `$ns::name` and `$::ns::name` work) but never
 *             trailing -- a colon run is consumed only when a name character
 *             follows it. NAME must be non-empty.
 *
 * The lookup is Tcl_GetVar2Ex(interp, NAME, NULL, TCL_GLOBAL_ONLY): the only
 * Tcl API called here, with no TCL_LEAVE_ERR_MSG so the interpreter result is
 * not touched. It is a variable READ, which is NOT the same thing as a hash
 * lookup -- a `trace ... read` on the named global runs on it (issue 0819).
 * No read trace ships; GUARD3 pins that. A defined variable's value is appended
 * VERBATIM and is never rescanned (a value that itself contains a `$` is data).
 * An undefined one is copied through as its own literal text by
 * append_unresolved_ref().
 *
 * `(` IS NEVER AN INDEX OPENER (issue 0812 decision D2). `$a(1)` means the
 * value of `a` followed by the two literal characters `(1)`, not an array
 * element. Measured cost in the shipped corpus: zero -- `grep -rn '\$env('
 * --include=*.sch --include=*.sym` is empty tree-wide and the complete set of
 * shipped `rawfile=` values is three `$netlist_dir/...` spellings plus the bare
 * name `distrib`. The benefit is that "no array index is ever parsed" is a
 * property of THIS SCANNER, checkable by reading it, rather than a claim about
 * what some Tcl entry point does with a string.
 *
 * TCL_GLOBAL_ONLY keeps the OLD lookup scope: the tclvareval() this replaces
 * evaluated with TCL_EVAL_GLOBAL (scheduler.c), so `$netlist_dir` resolved
 * globally even when the caller was inside a proc, and dropping that would
 * quietly break every `$netlist_dir/...` graph attribute read from inside one.
 *
 * No `$` in the input means expansion is provably the identity, so skip the
 * scan entirely. */
const char *expand_tcl_vars(const char *s, char *dest, int destsize)
{
  const char *p;      /* read cursor: points at the `$` being considered */
  const char *q;      /* scan cursor inside a reference */
  const char *name;   /* first byte of NAME */
  const char *c;      /* colon-run probe */
  const char *valstr; /* a resolved variable's value */
  Tcl_Obj *val;
  char namebuf[512];
  int pos = 0;        /* write cursor into dest */
  int namelen;

  if(destsize <= 0) return dest;
  if(!s) { dest[0] = '\0'; return dest; }
  if(!s[0] || !interp || !strchr(s, '$')) return copy_literal(s, dest, destsize);

  dest[0] = '\0';
  p = s;
  while(*p) {
    if(*p != '$') {
      append_n(dest, destsize, &pos, p, 1);
      p++;
      continue;
    }
    /* a `$`: try the two recognised spellings, else emit a literal `$` */
    q = p + 1;
    if(*q == '{') {
      name = q + 1;
      q = name;
      while(*q && *q != '}' && *q != '(' && *q != ')') q++;
      if(*q != '}' || q == name) {          /* unterminated, empty, or parens */
        append_n(dest, destsize, &pos, p, 1);
        p++;
        continue;
      }
      namelen = (int)(q - name);
      q++;                                  /* step past the `}` */
    } else {
      name = q;
      for(;;) {
        if(is_var_name_char((unsigned char)*q)) { q++; continue; }
        if(*q == ':' && q[1] == ':') {
          c = q;
          while(*c == ':') c++;
          if(is_var_name_char((unsigned char)*c)) { q = c; continue; }
        }
        break;
      }
      namelen = (int)(q - name);
      if(namelen == 0) {                    /* a bare `$` */
        append_n(dest, destsize, &pos, p, 1);
        p++;
        continue;
      }
    }
    if(namelen >= (int)sizeof(namebuf)) {   /* absurdly long: it is just text */
      append_unresolved_ref(dest, destsize, &pos, p, (int)(q - p));
      p = q;
      continue;
    }
    memcpy(namebuf, name, (size_t)namelen);
    namebuf[namelen] = '\0';
    val = Tcl_GetVar2Ex(interp, namebuf, NULL, TCL_GLOBAL_ONLY);
    if(val) {
      valstr = Tcl_GetString(val);
      append_n(dest, destsize, &pos, valstr, (int)strlen(valstr));
    } else {
      append_unresolved_ref(dest, destsize, &pos, p, (int)(q - p));
    }
    p = q;
  }
  return dest;
}

/* THE raw-file path resolver: `~/` in C, then variables expanded as data. One
 * resolver for read / switch / clear because all three key the extra_raw_arr
 * registry off the string the READ arm stored and compare it with strcmp() --
 * if the arms resolved differently, `xschem raw clear $f` would stop matching
 * what `xschem raw read $f` stored (src/ase.tcl does exactly that pair).
 * It is IDEMPOTENT ON EVERY SPELLING THAT SHIPS, which is what the registry
 * needs: scheduler.c's annotate_op branch feeds an already-resolved
 * xctx->raw->rawfile back through the clear arm, the output carries no leading
 * `~/`, and `$netlist_dir/x.raw` resolves to an absolute path with no `$` left
 * in it. Checks KEY1/KEY3, tests/headless/test_raw_read_dispatch.tcl.
 *
 * ⚠ IT IS NOT IDEMPOTENT IN GENERAL, and an earlier revision of this block
 * claimed it was, for a reason that is wrong: it said a `$` reaching the
 * output "survived by being UNRESOLVABLE, so the second pass leaves it alone".
 * A `$` also reaches the output when a DEFINED variable's VALUE contains one,
 * because a value is never rescanned -- which is the safety property itself.
 * Measured (issue 0820): with ::lvl2 holding the literal text `$lvl1`,
 * resolving `$lvl2` yields `$lvl1`, and resolving THAT yields the path. The
 * live two-pass route is a graph `%` rawfile field (node_token_split() resolves
 * it, then extra_rawfile() resolves it again), so such a spelling loads under a
 * registry key that a one-pass `xschem raw clear <same spelling>` cannot match.
 * Unchanged from HEAD -- HEAD's `subst` did not rescan a value either and the
 * double pass predates this fix -- and no shipped spelling reaches it. */
const char *resolve_rawfile_path(const char *s, char *dest, int destsize)
{
  char tilde_expanded[PATH_MAX + 100];

  if(destsize <= 0) return dest;
  if(!s) { dest[0] = '\0'; return dest; }
  expand_tilde(s, tilde_expanded, (int)S(tilde_expanded));
  return expand_tcl_vars(tilde_expanded, dest, destsize);
}

/* CALL A TCL PROC WITH DATA ARGUMENTS, WITHOUT CONCATENATING THEM INTO THE
 * SCRIPT -- issues 0817 (section Z.2), 0827, 0829.
 *
 * `cmd` and `tail` are PROGRAM TEXT: a C string literal at every call site --
 * the FN07 source scan in tests/headless/test_raw_read_dispatch.tcl keeps
 * `cmd` that way -- with the single exception of a value the C side itself
 * FORMATTED, such as my_itoa()'s decimal pin count in token.c. `a1` and `a2`
 * are DATA: a filename, a `.sch` property value,
 * a symbol name, a message composed in C. They are handed to the interpreter
 * as GLOBAL VARIABLES and referenced with a `$::` substitution, because a
 * variable substitution's result is ONE word and is NEVER re-parsed -- so no
 * byte in them can escape into script.
 *
 * What it replaces, in three spellings of ONE defect:
 *     tclvareval("someproc {", x, "}", NULL);
 *     my_snprintf(c, S(c), "someproc {%s}", x); tcleval(c);
 *     tclvareval("someproc [list ", x, "]", NULL);
 * A `}` in x closed the brace group and everything after it RAN AS TCL, and
 * `\}` is the `.sch` format's OWN escape for a literal brace -- so a
 * WELL-FORMED, not corrupt, schematic could carry one. The `[list ...]`
 * spelling reads as the safe form and is not: the bracket is a command
 * substitution in the OUTER script and runs while that script's words are
 * being parsed, before `list` is ever reached.
 * Driven on an unmodified tree, all three with --nogui and no dialog: a mailed
 * `.sch` whose instance carries `schematic="x\} ... exec touch HOST ..."`
 * created the host file on a plain descend (0827, both call sites of
 * cellview_sch_path); a crafted FILENAME did it on `xschem load` (0817 Z.2);
 * a schematic whose FILENAME contains `[exec touch HOST]` did it on
 * `xschem netlist` (0829).
 *
 * This is the route backannot_refuse_digital() (save.c) already took, and that
 * the three sym-path wrappers in actions.c took for issue 0825. It is NOT a
 * second path resolver: it expands nothing and resolves nothing, so the
 * raw-file registry's strcmp() key (issue 0812) is untouched and no route
 * gains a second resolution pass (issue 0820). It adds no `trace ... read`
 * surface either -- it calls Tcl_SetVar, not Tcl_GetVar2Ex (issue 0819,
 * which GUARD3 pins).
 *
 * The globals are deliberately NOT unset afterwards: Tcl_UnsetVar can reset
 * the interpreter result, and the interpreter result IS the return value here
 * (call sites hold it as a `const char *`, exactly as with abs_sym_path()).
 * ONE shared name pair serves every call site: Tcl substitutes the variable
 * into the argument word BEFORE the proc body runs, so a proc that re-enters
 * C and calls tcl_call() again cannot corrupt the outer call's built word.
 *
 * A caller must NOT pass tclresult() straight in as a1 or a2: tclsetvar()
 * writes through the interpreter and invalidates that pointer. Copy it into a
 * local buffer first -- token.c sanitize() and actions.c launcher() do. */
static const char *tcl_call_core(const char *cmd, const char *a1, const char *mid,
                                const char *a2, const char *tail)
{
  char script[512];

  tclsetvar("__tcl_call_a1", a1 ? a1 : "");
  if(a2) tclsetvar("__tcl_call_a2", a2);
  my_snprintf(script, S(script), "%s $::__tcl_call_a1%s%s%s%s%s",
              cmd ? cmd : "",
              (mid && mid[0]) ? " " : "", (mid && mid[0]) ? mid : "",
              a2 ? " $::__tcl_call_a2" : "",
              (tail && tail[0]) ? " " : "", (tail && tail[0]) ? tail : "");
  tcleval(script);
  return tclresult();
}

const char *tcl_call(const char *cmd, const char *a1, const char *a2, const char *tail)
{
  return tcl_call_core(cmd, a1, NULL, a2, tail);
}

/* `<cmd> $a1 <mid> $a2` -- for the procs whose two DATA words are separated by a
 * literal switch, the only shape tcl_call()'s argument order cannot express.
 * One caller family: `netlist <file> show|noshow <cellname>` in the five
 * netlisters, where BOTH data words derive from the schematic's own filename. */
const char *tcl_call_mid(const char *cmd, const char *a1, const char *mid, const char *a2)
{
  return tcl_call_core(cmd, a1, mid, a2, NULL);
}
size_t my_mstrcat(int id, char **str, const char *add, ...)
{
  va_list args;
  const char *append_str;
  size_t s, a;

  if(add == NULL) return 0;
  s = 0;
  if(*str != NULL) s = strlen(*str);
  va_start(args, add);
  append_str = add;
  do {
    if( *str != NULL) {
      if(append_str[0]) {
        a = strlen(append_str) + 1;
        my_realloc(id, str, s + a );
        memcpy(*str + s, append_str, a);
        s += a - 1;
        dbg(3,"my_mstrcat(%d,): reallocated string %s\n", id, *str);
      }
    } else {
      if(append_str[0]) {
        a = strlen(append_str) + 1;
        *str = my_malloc(id, a);
        memcpy(*str, append_str, a);
        s = a - 1;
        dbg(3,"my_mstrcat(%d,): allocated string %s\n", id, *str);
      }
    }
    append_str = va_arg(args, const char *);
  } while(append_str);
  va_end(args);
  return s;
}

/* Append one `key=value` attribute to a property string, writing an EMPTY value
 * as the QUOTED form key="" -- issue 0183.
 *
 * A property string is whitespace-separated key=value tokens, and get_tok_value()
 * SKIPS the whitespace after '=' before reading the value. That skip is deliberate
 * and load-bearing: xschem_library/ngspice_verilog_cosim/tb_sar_adc.sch:176 writes
 * `dac_bridge_model= dac_buff` with a space and means the value `dac_buff`. The
 * consequence is that an empty value followed by another token makes the first key
 * swallow the second one WHOLE -- "name= dir=in ..." yields name == "dir=in" and no
 * `dir` attribute at all. `key=""` is the grammar's way to say empty: it reads back
 * as present-with-an-empty-value and the next token survives.
 *
 * Note the quotes must be part of a LITERAL, not wrapped around the variable:
 * my_mstrcat() SKIPS an empty argument and keeps walking its varargs (see above),
 * which is exactly what produces the bare `key=` in the first place.
 *
 * A value that is NULL, empty, or nothing but separator characters (see str_is_blank()
 * in token.c) is written as the quoted empty form.
 *
 * `tail`, if non-NULL, is appended after the value -- typically the "\n" or " "
 * separating this attribute from the next. Callers whose value is provably
 * non-empty do not need this and can keep using my_mstrcat() directly. */
size_t my_mstrcat_tok(int id, char **str, const char *key, const char *value, const char *tail)
{
  size_t s;
  s = my_mstrcat(id, str, key, "=", NULL);
  /* str_is_blank(), not value[0]: a value made only of separator characters is just as
   * empty to get_tok_value() as "" is, and swallows the next token exactly the same way.
   * `xschem add_symbol_pin 0 100 { } in` measured `name=<<dir=in>>` with dir GONE. */
  if(!str_is_blank(value)) s = my_mstrcat(id, str, value, NULL);
  else                     s = my_mstrcat(id, str, "\"\"", NULL);
  if(tail && tail[0])   s = my_mstrcat(id, str, tail, NULL);
  return s;
}

size_t my_strcat(int id, char **str, const char *append_str)
{
  size_t s, a;
  dbg(3,"my_strcat(%d,): str=%s  append_str=%s\n", id,
    *str? *str : "<NULL>", append_str ? append_str : "<NULL>");
  if( *str != NULL)
  {
    s = strlen(*str);
    if(append_str == NULL || append_str[0]=='\0') return s;
    a = strlen(append_str) + 1;
    my_realloc(id, str, s + a );
    memcpy(*str + s, append_str, a);
    dbg(3,"my_strcat(%d,): reallocated string %s\n", id, *str);
    return s + a - 1;
  } else { /* str = NULL */
    if(append_str == NULL || append_str[0] == '\0') return 0;
    a = strlen(append_str) + 1;
    *str = my_malloc(id, a );
    memcpy(*str, append_str, a);
    dbg(3,"my_strcat(%d,): allocated string %s\n", id, *str);
    return a - 1;
  }
}
/* same as my_strcat, but appending "" to NULL returns "" instead of NULL */
size_t my_strcat2(int id, char **str, const char *append_str)
{
  size_t s, a;
  dbg(3,"my_strcat(%d,): str=%s  append_str=%s\n", id,
    *str? *str : "<NULL>", append_str ? append_str : "<NULL>");
  if( *str != NULL)
  {
    s = strlen(*str);
    if(append_str == NULL || append_str[0]=='\0') return s;
    a = strlen(append_str) + 1;
    my_realloc(id, str, s + a );
    memcpy(*str + s, append_str, a);
    dbg(3,"my_strcat(%d,): reallocated string %s\n", id, *str);
    return s + a - 1;
  } else { /* str == NULL */
    if(append_str == NULL ) return 0;
    a = strlen(append_str) + 1;
    *str = my_malloc(id, a );
    memcpy(*str, append_str, a);
    dbg(3,"my_strcat(%d,): allocated string %s\n", id, *str);
    return a - 1;
  }
}
size_t my_strncat(int id, char **str, size_t n, const char *append_str)
{
 size_t s, a;
 dbg(3,"my_strncat(%d,): str=%s  append_str=%s\n", id,
    *str? *str : "<NULL>", append_str ? append_str : "<NULL>");
 a = strlen(append_str) + 1;
 if(a > n + 1) a = n + 1;
 if( *str != NULL)
 {
  s = strlen(*str);
  if(append_str == NULL || append_str[0] == '\0') return s;
  my_realloc(id, str, s + a );
  memcpy(*str + s, append_str, a);
  *(*str + s + a - 1) = '\0';
  dbg(3,"my_strncat(%d,): reallocated string %s\n", id, *str);
  return s + a - 1;
 }
 else
 {
  if(append_str == NULL || append_str[0] == '\0') return 0;
  *str = my_malloc(id,  a );
  memcpy(*str, append_str, a);
  *(*str + a - 1) = '\0';
  dbg(3,"my_strncat(%d,): allocated string %s\n", id, *str);
  return a - 1;
 }
}
void *my_calloc(int id, size_t nmemb, size_t size)
{
   void *ptr;
   if(size*nmemb > 0) {
     ptr=calloc(nmemb, size);
     if(ptr == NULL)
        fprintf(errfp,"my_calloc(%d,): allocation failure %ld * %ld bytes\n", id, nmemb, size);
     dbg(3, "\nmy_calloc(%d,): allocating %p , %lu bytes\n",
               id, ptr, (unsigned long) (size*nmemb));
   }
   else ptr = NULL;
   return ptr;
}
void *my_malloc(int id, size_t size)
{
 void *ptr;
 if(size>0) {
   ptr=malloc(size);
   if(ptr == NULL) fprintf(errfp,"my_malloc(%d,): allocation failure for %ld bytes\n", id, size);
   dbg(3, "\nmy_malloc(%d,): allocating %p , %lu bytes\n", id, ptr, (unsigned long) size);
 }
 else ptr=NULL;
 return ptr;
}
void my_realloc(int id, void *ptr,size_t size)
{
 void *a;
 char old[100] = "";
 void *tmp;
 a = *(void **)ptr;
 if(debug_var > 2) my_snprintf(old, S(old), "%p", a);
 if(size == 0) {
   free(*(void **)ptr);
   dbg(3, "\nmy_free(%d,):  my_realloc_freeing %p\n",id, *(void **)ptr);
   *(void **)ptr=NULL;
 } else {
   tmp = realloc(*(void **)ptr,size);
   if(tmp == NULL) {
     fprintf(errfp,"my_realloc(%d,): allocation failure for %ld bytes\n", id, size);
   } else {
      *(void **)ptr = tmp;
      dbg(3, "\nmy_realloc(%d,): reallocating %s --> %p to %lu bytes\n",
             id, old, *(void **)ptr,(unsigned long) size);
   }
 }
}
char *my_free(int id, void *ptr)
{
 if(*(void **)ptr) {
   dbg(3, "\nmy_free(%d,):  freeing %p\n", id, *(void **)ptr);
   free(*(void **)ptr);
   *(void **)ptr=NULL;
 } else {
   dbg(3, "\n--> my_free(%d,): trying to free NULL pointer\n", id);
 }
 return NULL;
}
/* n characters at most are copied, *d will be always NUL terminated if *s does
 *   not fit(d[n-1]='\0')
 * return # of copied characters
 */
int my_strncpy(char *d, const char *s, size_t n)
{
  int i = 0;
  n -= 1;
  dbg(3, "my_strncpy():  copying %s to %lu\n", s, (unsigned long)d);
  while( (d[i] = s[i]) )
  {
    if(i == n) {
      if(s[i] != '\0') dbg(1, "my_strncpy(): overflow, n=%d, s=%s\n", n+1, s);
      d[i] = '\0';
      return i;
    }
    ++i;
  }
  return i;
}
char *strtolower(char* s) {
  char *p;
  if(s) for(p=s; *p; p++) *p=(char)tolower(*p);
  return s;
}
char *strtoupper(char* s) {
  char *p;
  if(s) for(p=s; *p; p++) *p=(char)toupper(*p);
  return s;
}
/* fast convert (decimal) string to float */
float my_atof(const char *p)
{
  static const float p10[]={
    1e-1f, 1e-2f, 1e-3f, 1e-4f, 1e-5f, 1e-6f, 1e-7f, 1e-8f
  };
  int frac;
  float sign, value, scale;
  unsigned int exponent = 0;

  /* skip initial spaces */
  while(SPC(*p)) p++;
  /* sign */
  sign = 1.0;
  if(*p == '-') {
    sign = -1.0;
    ++p;
  } else if(*p == '+') {
    ++p;
  }
  /* Get digits */
  for(value = 0.0; DGT(*p); p++) {
    value = value * 10.0f + (*p - '0');
  }
  /* get fractional part */
  if(*p == '.') {
    int cnt = 0;
    ++p;
    while (DGT(*p)) {
      if(cnt < 8) value += (*p - '0') * p10[cnt++];
      ++p;
    }
  }
  /* Exponent */
  frac = 0;
  scale = 1.0;
  if((*p == 'e') || (*p == 'E')) {
    /* Exponent sign */
    ++p;
    if(*p == '-') {
      frac = 1;
      ++p;
    } else if(*p == '+') p++;
    /* Get exponent. */
    for(; DGT(*p); p++) {
      exponent = exponent * 10 + (*p - '0');
    }
    if(exponent > 38) exponent = 38;
    /* Scale result */
    while(exponent >= 12) { scale *= 1E12f; exponent -= 12; }
    while(exponent >=  4) { scale *= 1E4f;  exponent -=  4; }
    while(exponent >   0) { scale *= 10.0f; exponent -=  1; }
    return sign * (frac ? (value / scale) : (value * scale));
  }
  return sign * value;
}
/* fast convert (decimal) string to double */
double my_atod(const char *p)
{
  static const double p10[]={
    1e-1, 1e-2, 1e-3, 1e-4, 1e-5, 1e-6, 1e-7, 1e-8, 1e-9,
    1e-10, 1e-11, 1e-12, 1e-13, 1e-14, 1e-15, 1e-16, 1e-17, 1e-18
  };
  int frac;
  double sign, value, scale;
  unsigned int exponent = 0;

  /* skip initial spaces */
  while(SPC(*p)) p++;
  /* sign */
  sign = 1.0;
  if(*p == '-') {
    sign = -1.0;
    ++p;
  } else if(*p == '+') {
    ++p;
  }
  /* Get digits */
  for(value = 0.0; DGT(*p); p++) {
    value = value * 10.0 + (*p - '0');
  }
  /* get fractional part */
  if(*p == '.') {
    int cnt = 0;
    ++p;
    while (DGT(*p)) {
      if(cnt < 18) value += (*p - '0') * p10[cnt++];
      ++p;
    }
  }
  /* Exponent */
  frac = 0;
  scale = 1.0;
  if((*p == 'e') || (*p == 'E')) {
    /* Exponent sign */
    ++p;
    if(*p == '-') {
      frac = 1;
      ++p;
    } else if(*p == '+') p++;
    /* Get exponent. */
    for(; DGT(*p); p++) {
      exponent = exponent * 10 + (*p - '0');
    }
    if(exponent > 308) exponent = 308;
    /* Scale result */
    while(exponent >= 50) { scale *= 1E50; exponent -= 50; }
    while(exponent >=  8) { scale *= 1E8;  exponent -=  8; }
    while(exponent >   0) { scale *= 10.0; exponent -=  1; }
    return sign * (frac ? (value / scale) : (value * scale));
  }
  return sign * value;
}
/* replace substring 'rep' in 'str' with 'with', if 'rep' not preceeded by an 'escape' char
 * 'count' indicates the number of replacements to do or all if -1
 */
char *str_replace(const char *str, const char *rep, const char *with, int escape, int count)
{
  static char *result = NULL;
  static size_t size=0;
  size_t result_pos = 0;
  size_t rep_len;
  size_t with_len;
  const char *s = str;
  int cond;
  int replacements = 0;

  if(s==NULL || rep == NULL || with == NULL || rep[0] == '\0') {
    my_free(_ALLOC_ID_, &result);
    size = 0;
    return NULL;
  }
  rep_len = strlen(rep);
  with_len = strlen(with);
  dbg(1, "str_replace(): %s, %s, %s\n", s, rep, with);
  if( size == 0 ) {
    size = CADCHUNKALLOC;
    my_realloc(_ALLOC_ID_, &result, size);
  }
  while(*s) {
    STR_ALLOC(&result, result_pos + with_len + 1, &size);

    cond = (count == -1 || replacements < count)  &&
           ((s == str) || ((*(s - 1) != escape))) &&
           (!strncmp(s, rep, rep_len));
    if(cond) {
      my_strncpy(result + result_pos, with, with_len + 1);
      result_pos += with_len;
      s += rep_len;
      replacements++;
    } else {
      result[result_pos++] = *s++;
    }
  }
  result[result_pos] = '\0';
  dbg(1, "str_replace(): returning %s\n", result);
  return result;
}
