/* File: save.c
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

/* issue 1990: this file gives a file its group and its bits through an open descriptor
 * (fchown(), fchmod()), cuts one through it (ftruncate()) and opens a file that is there
 * without following a link (O_NOFOLLOW). The feature level the build names (config.h:
 * _XOPEN_SOURCE with no value) declares none of them, so this file asks for POSIX of 2008,
 * before any header. Not where the system declares them all by itself (Apple); the other
 * platform's branch is not touched. */
#if defined(__unix__) && !defined(__APPLE__)
#define _POSIX_C_SOURCE 200809L
#endif
#include "xschem.h"
#ifdef __unix__
#include <dirent.h>   /* issue 1958: backup_part_sweep() */
#include <errno.h>
#include <utime.h>    /* issue 2300: backup_left_gets_save_time() */
#endif
#ifdef __unix__
#include <sys/wait.h>  /* waitpid */
#endif


/* splits a command string into argv-like arguments
 * return # of args in *argc
 * argv[*argc] is always set to NULL
 * parse_cmd_string(NULL, NULL) to clear static allocated data */
#define PARSE_SIZE 128
char **parse_cmd_string(const char *cmd, int *argc)
{
  static char *cmd_copy = NULL;
  static char *argv[PARSE_SIZE];
  char *cmd_ptr, *cmd_save;
  dbg(1, "parse_cmd_string(): cmd=|%s|\n", cmd ? cmd : "<NULL>");
  if(!cmd || !cmd[0]) {
    if(cmd_copy) my_free(_ALLOC_ID_, &cmd_copy);
    return NULL;
  }
  *argc = 0;
  my_strdup2(_ALLOC_ID_, &cmd_copy, cmd);
  cmd_ptr = cmd_copy;
  while( (argv[*argc] = my_strtok_r(cmd_ptr, " \t", "'\"", 0, &cmd_save)) ) {
    cmd_ptr = NULL;
    dbg(1, "--> %s\n", argv[*argc]);
    (*argc)++;
    if(*argc + 1 >= PARSE_SIZE) break; /* leave one element for the last NULL pointer */
  }
  argv[*argc] = NULL; /*terminating pointer needed by execvp() */
  return argv;
}

/* get an input databuffer (din[ilen]), and a shell command (cmd) that reads stdin
 * and writes stdout, return the result in dout[olen].
 * Caller must free the returned buffer.
 */
#ifdef __unix__
int filter_data(const char *din,  const size_t ilen,
           char **dout, size_t *olen,
           const char *cmd)
{
  int p1[2]; /* parent -> child, 0: read, 1: write */
  int p2[2]; /* child -> parent, 0: read, 1: write */
  int ret = 0, wstatus;
  pid_t pid;
  size_t bufsize = 32768, oalloc = 0, n = 0;
  void (*old_sigpipe)(int);

  if(!cmd) { /* basic check */
    *dout = NULL;
    *olen = 0;
    return 1;
  }

  dbg(1, "filter_data(): ilen=%ld, cmd=%s\n", ilen, cmd);
  if(pipe(p1) == -1) dbg(0, "filter_data(): pipe creation failed\n");
  if(pipe(p2) == -1) dbg(0, "filter_data(): pipe creation failed\n");

  dbg(1, "p1[0] = %d\n", p1[0]);
  dbg(1, "p1[1] = %d\n", p1[1]);
  dbg(1, "p2[0] = %d\n", p2[0]);
  dbg(1, "p2[1] = %d\n", p2[1]);


  /* so attempting write/read a broken pipe won't kill program */
  old_sigpipe = signal(SIGPIPE, SIG_IGN);
/*
 *                                  p2
 *  -------------------   p2[0] <--------- p2[1]   -------------------
 * |   Parent program  |                          |   Child filter    |
 *  -------------------   p1[1] ---------> p1[0]   -------------------
 *                                  p1
 */
  fflush(NULL); /* flush all stdio streams before process forking */
  if( (pid = fork()) == 0) { /* child process */
    #if 1
    char **av;
    int ac;
    #endif
    /* child */
    debug_var = 0; /* do not log child allocations, see below */
    close(p1[1]); /* only read from p1 */
    close(p2[0]); /* only write to p2 */
    close(0); /* dup2(p1[0],0); */  /* connect read side of read pipe to stdin */
    if(dup(p1[0]) == -1) dbg(0, "filter_data(): dup() call failed\n");
    close(p1[0]);
    close(1); /* dup2(p2[1],1); */ /* connect write side of write pipe to stdout */
    if(dup(p2[1]) == -1) dbg(0, "filter_data(): dup() call failed\n");
    close(p2[1]);

    #if 1
    av = parse_cmd_string(cmd, &ac);
    /* ATTENTION: above parse_cmd_string() 'cmd_copy' allocated string is not (can not be) freed
     * since av[] points into it, * so it may appear as leaked memory. This is the reason I set
     * debug_var=0 in child. (avoid false warnings).
     * Following execvp() clears all process data, nothing is leaked. */
    if(execvp(av[0], av) == -1) {
    #endif

    #if 0
    if(execl("/bin/sh", "sh", "-c", cmd, (char *) NULL) == -1) {
    #endif

    #if 0
    if(system(cmd) == -1) {
    #endif

      fprintf(stderr, "error: conversion failed\n");
      ret = 1;
    }
    _exit(ret); /* childs should always use _exit() to avoid
                 * flushing open stdio streams and other unwanted side effects */
  }
  /* parent */
  close(p1[0]); /*only write to p1 */
  close(p2[1]); /* only read from p2 */
  if(din && ilen) {
    if(write(p1[1], din, ilen) != ilen) { /* write input data to pipe */
      fprintf(stderr, "filter_data() write to pipe failed or not completed\n");
      ret = 1;
    }
  }
  fsync(p1[1]);
  close(p1[1]);
  if(!ret) {
    oalloc = bufsize + 1; /* add extra space for final '\0' */
    *dout = my_malloc(_ALLOC_ID_, oalloc);
    *olen = 0;
    while( (n = read(p2[0], *dout + *olen, bufsize)) > 0) {
      *olen += n;
      dbg(1, "filter_data(): olen=%d, oalloc=%d\n", *olen, oalloc);
      if(*olen + bufsize + 1 >= oalloc) { /* allocate for next read */
        oalloc = *olen + bufsize + 1; /* add extra space for final '\0' */
        oalloc = ((oalloc << 2) + oalloc) >> 2; /* size up 1.25x */
        dbg(1, "filter_data() read %ld bytes, reallocate dout to %ld bytes, bufsize=%ld\n", n, oalloc, bufsize);
        my_realloc(_ALLOC_ID_, dout, oalloc);
      }
    }
    if(*olen) (*dout)[*olen] = '\0'; /* so (if ascii) it can be used as a string */
  }
  if(n < 0 || !*olen) {
    if(oalloc) {
      my_free(_ALLOC_ID_, dout);
      *olen = 0;
    }
    fprintf(stderr, "no data read\n");
    ret = 1;
  }
  waitpid(pid, &wstatus, 0); /* write for child process to finish and unzombie it */
  close(p2[0]);
  /* Put back what was in force, which is not the default action: Tcl ignores
   * SIGPIPE from its start, and Tcl code that writes to a program that has
   * ended (src/opserver.tcl) counts on the write failing, not on the signal. */
  signal(SIGPIPE, old_sigpipe == SIG_ERR ? SIG_IGN : old_sigpipe);

  if(WIFEXITED(wstatus)) dbg(1, "Child exited normally\n");
  dbg(1, "Child exit status=%d\n", WEXITSTATUS(wstatus));
  if(WIFSIGNALED(wstatus))dbg(1, "Child was terminated by signal\n");
  return ret;
}
#else /* anyone wanting to write a similar function for windows Welcome! */
int filter_data(const char* din, const size_t ilen,
  char** dout, size_t* olen,
  const char* cmd)
{
  *dout = NULL;
  *olen = 0;
  return 1;
}
#endif

/* Caller should free returned buffer */
/* set brk to 1 if you want newlines added */
char *base64_encode(const unsigned char *data, const size_t input_length, size_t *output_length, int brk) {
  static const char b64_enc[] = {
    'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H',
    'I', 'J', 'K', 'L', 'M', 'N', 'O', 'P',
    'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X',
    'Y', 'Z', 'a', 'b', 'c', 'd', 'e', 'f',
    'g', 'h', 'i', 'j', 'k', 'l', 'm', 'n',
    'o', 'p', 'q', 'r', 's', 't', 'u', 'v',
    'w', 'x', 'y', 'z', '0', '1', '2', '3',
    '4', '5', '6', '7', '8', '9', '+', '/'
  };
  static int mod_table[] = {0, 2, 1};
  int i, j, cnt;
  size_t alloc_length;
  char *encoded_data;
  int octet_a, octet_b, octet_c, triple;


  *output_length = 4 * ((input_length + 2) / 3);
  alloc_length = (1 + (*output_length / 4096)) * 4096;
  encoded_data = my_malloc(_ALLOC_ID_, alloc_length);
  if (encoded_data == NULL) return NULL;
  cnt = 0;

  for (i = 0, j = 0; i < input_length;) {
    octet_a = i < input_length ? (unsigned char)data[i++] : 0;
    octet_b = i < input_length ? (unsigned char)data[i++] : 0;
    octet_c = i < input_length ? (unsigned char)data[i++] : 0;
    triple = (octet_a << 16) + (octet_b << 8) + octet_c;
    if(j + 10  >= alloc_length) {
       dbg(1, "alloc-length=%ld, j=%d, output_length=%ld\n", alloc_length, j, *output_length);
       alloc_length += 4096;
       my_realloc(_ALLOC_ID_, &encoded_data, alloc_length);
    }
    if(brk && ( (cnt & 31) == 0) ) {
      *output_length += 1;
      encoded_data[j++] = '\n';
    }
    encoded_data[j++] = b64_enc[(triple >> 18) & 0x3F];
    encoded_data[j++] = b64_enc[(triple >> 12) & 0x3F];
    encoded_data[j++] = b64_enc[(triple >> 6) & 0x3F];
    encoded_data[j++] = b64_enc[(triple) & 0x3F];
    ++cnt;
  }
  for (i = 0; i < mod_table[input_length % 3]; ++i)
    encoded_data[*output_length - 1 - i] = '=';
  encoded_data[*output_length] = '\0'; /* add \0 at end so it can be used as a regular char string */
  return encoded_data;
}

/* Caller should free returned buffer */
unsigned char *base64_decode(const char *data, const size_t input_length, size_t *output_length) {
  static const unsigned char b64_dec[256] = {
    0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f,
    0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f,
    0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3e, 0x3f, 0x3f, 0x3f, 0x3f,
    0x34, 0x35, 0x36, 0x37, 0x38, 0x39, 0x3a, 0x3b, 0x3c, 0x3d, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f,
    0x3f, 0x00, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08, 0x09, 0x0a, 0x0b, 0x0c, 0x0d, 0x0e,
    0x0f, 0x10, 0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17, 0x18, 0x19, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f,
    0x3f, 0x1a, 0x1b, 0x1c, 0x1d, 0x1e, 0x1f, 0x20, 0x21, 0x22, 0x23, 0x24, 0x25, 0x26, 0x27, 0x28,
    0x29, 0x2a, 0x2b, 0x2c, 0x2d, 0x2e, 0x2f, 0x30, 0x31, 0x32, 0x33, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f,
    0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f,
    0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f,
    0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f,
    0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f,
    0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f,
    0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f,
    0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f,
    0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f, 0x3f
  };
  unsigned char *decoded_data;
  int i, j, sextet[4], triple, cnt, padding;
  size_t actual_length;

  actual_length = input_length;
  *output_length = input_length / 4 * 3 + 4; /* add 4 more just in case... */
  padding = 0;
  if (data[input_length - 1] == '=') padding++;
  if (data[input_length - 2] == '=') padding++;
  decoded_data = my_malloc(_ALLOC_ID_, *output_length);
  if (decoded_data == NULL) return NULL;
  cnt = 0;
  for (i = 0, j = 0; i < input_length;) {
    if(data[i] == '\n' || data[i] == ' '  || data[i] == '\r' || data[i] == '\t') {
      dbg(1, "base64_decode(): white space: i=%d, cnt=%d, j=%d\n", i, cnt, j);
      actual_length--;
      ++i;
      continue;
    }
    sextet[cnt & 3] = data[i] == '=' ? 0 : b64_dec[(int)data[i]];
    if((cnt & 3) == 3) {
      triple = (sextet[0] << 18) + (sextet[1] << 12) + (sextet[2] << 6) + (sextet[3]);
      decoded_data[j++] = (unsigned char)((triple >> 16) & 0xFF);
      decoded_data[j++] = (unsigned char)((triple >> 8) & 0xFF);
      decoded_data[j++] = (unsigned char)((triple) & 0xFF);
    }
    ++cnt;
    ++i;
  }
  *output_length = actual_length / 4 * 3 - padding;
  return decoded_data;
}

/* Caller should free returned buffer */
/* set brk to 1 if you want newlines added */
unsigned char *ascii85_encode(const unsigned char *data, const size_t input_length, size_t *output_length) {
  static const char b85_enc[] = {
    '!', '"', '#', '$', '%', '&', '\'', '(',
    ')', '*', '+', ',', '-', '.', '/', '0',
    '1', '2', '3', '4', '5', '6', '7', '8',
    '9', ':', ';', '<', '=', '>', '?', '@',
    'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H',
    'I', 'J', 'K', 'L', 'M', 'N', 'O', 'P',
    'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X',
    'Y', 'Z', '[', '\\', ']', '^', '_', '`',
    'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h',
    'i', 'j', 'k', 'l', 'm', 'n', 'o', 'p',
    'q', 'r', 's', 't', 'u'
  };

  int padding = (4-(input_length % 4))%4;
  static unsigned int pow85[] = {1, 85, 7225, 614125, 52200625};
  unsigned char *paddedData = my_calloc(_ALLOC_ID_, input_length+padding, 1);
  unsigned char *encoded_data;
  int i, idx = 0;
  memcpy( paddedData, data, input_length);
  *output_length = 5*(input_length+padding)/4;
  encoded_data = my_malloc(_ALLOC_ID_, *output_length +1);
  encoded_data[*output_length]=0;
  for (i = 0; i < input_length+padding; i+=4)
  {
    unsigned int val = ((unsigned int)(paddedData[i])<<24) +  ((unsigned int)(paddedData[i+1])<<16) +
                    ((unsigned int)(paddedData[i+2])<<8) + ((unsigned int)(paddedData[i+3]));
    if (val==0)
    {
      encoded_data[idx]='z';
      *output_length-=4;
      ++idx;
      continue;
    }
    encoded_data[idx] = (unsigned char)(val / pow85[4]);
    val = val - encoded_data[idx] * pow85[4];
    encoded_data[idx]=b85_enc[encoded_data[idx]];
    ++idx;
    encoded_data[idx] = (unsigned char)(val / pow85[3]);
    val = val - encoded_data[idx] * pow85[3];
    encoded_data[idx]=b85_enc[encoded_data[idx]];
    ++idx;
    encoded_data[idx] = (unsigned char)(val / pow85[2]);
    val = val - encoded_data[idx] * pow85[2];
    encoded_data[idx]=b85_enc[encoded_data[idx]];
    ++idx;
    encoded_data[idx] = (unsigned char)(val / pow85[1]);
    val = val - encoded_data[idx] * pow85[1];
    encoded_data[idx]=b85_enc[encoded_data[idx]];
    ++idx;
    encoded_data[idx] = (unsigned char)val;
    encoded_data[idx]=b85_enc[encoded_data[idx]];
    ++idx;
  }
  my_free(_ALLOC_ID_, &paddedData);
  *output_length-=padding;
  encoded_data[*output_length]=0;
  return encoded_data;
}

/* Non-square 'r x c' matrix 'a' in-place transpose */
void transpose_matrix(double *a, int r, int c)
{
  double t; /* holds element to be replaced, eventually becomes next element to move */
  int size = r * c - 1;
  int next; /* location of 't' to be moved */
  int begin; /* holds start of cycle */
  int i;
  double tmp;
  char *done = my_calloc(_ALLOC_ID_, r, c); /* hash to mark moved elements */

  done[0] = done[size] = 1; /* first and last matrix elements are not moved. */
  i = 1;
  while (i < size) {
    begin = i;
    t = a[i];
    do {
      next = (i * r) % size;
      SWAP(a[next], t, tmp);
      dbg(1, "swap %g <--> %g\n", a[next], t);
      done[i] = 1;
      i = next;
    } while (i != begin);
    /* Get Next Move */
    for (i = 1; i < size && done[i]; i++) ;
  }
  my_free(_ALLOC_ID_, &done);
}

/* the empty line ngspice writes between ascii data points (LF and CRLF files
 * both exist in the wild) */
static int raw_ascii_blank_line(const char *line)
{
  return line[0] == '\n' || (line[0] == '\r' && line[1] == '\n');
}

/* Skip the ascii `Values:` block of a dataset the caller did not ask for.
 *
 * KNOWN DEFECT, deliberately left in place: see doc/claude/issues/0300-*.md.
 * `line[0] == '\n'` is the only point terminator here, so this does not
 * recognise a CRLF separator and has no bound at all -- a skipped block that is
 * missing its separators, or written with CRLF endings, makes this walk past
 * the block and eat the following plot's header, costing the whole read.
 *
 * A fix was written and REVERTED on 2026-08-09: counting value lines from the
 * plot's own header (npoints * lines_per_point) cures both, but trusts a header
 * that may over-declare its block, and then over-skips into the next plot's
 * `Plotname:` line -- measured as a silently deleted dataset with the read
 * still reporting success. A correct fix has to use the count as a BOUND while
 * still resynchronising on a blank separator and on a new header line. Issue
 * 0300 carries the measurements and the direction.
 */
static void skip_raw_ascii_points(int npoints, FILE *fd)
{
  char line[1024];
  int i;
  for(i = 0; i < npoints; i++) {
    while(1) {
      if(!fgets(line, 1024, fd)) {
        dbg(1, "premature end of ascii block\n");
        return;
      }
      if(line[0] == '\n') {
        dbg(1, "found empty line --> break\n");
        break;
      }
    }
  }
}

/* match `word` (already lower case) at the head of `p`, case insensitively.
 * Returns the number of characters consumed, 0 if it does not match. */
static int raw_ascii_kw(const char *p, const char *word)
{
  int n = 0;
  while(word[n]) {
    if(tolower((unsigned char)p[n]) != word[n]) return 0;
    n++;
  }
  return n;
}

/* 1 if `line` starts (after blanks) with something that can be a value.
 * Second terminator of an ascii data point, see read_raw_ascii_point().
 *
 * NON FINITE VALUES (regression found reviewing the issue 0213 fix, fixed the
 * same day). A C library prints a non finite double as a WORD -- glibc's "%e"
 * gives `nan`, `-nan`, `inf`, `-inf`, "%E" gives `NAN`/`INF`, C99 also allows
 * `nan(n-char-sequence)` and `infinity` -- so an ascii raw carrying one has
 * value lines that start with a letter. A digits-only predicate classified
 * those as junk, which under bound 2 ends the point: the point is short, the
 * dataset is a read failure, and ONE non finite sample anywhere costs the whole
 * file (`raw_read(): no useful data found`, every later query "No raw file
 * loaded"). Before the 0213 fix such a line fell through to my_atof(), the
 * point was full size and the file loaded with every healthy signal intact --
 * a degraded read, not a total one. Turning that into a total one is a
 * regression, so the words are accepted here.
 *
 * DECISION (2026-08-09) on exactly which spellings count, since the choice was
 * open: an optional sign, then `nan` (with an optional parenthesised payload)
 * or `inf`/`infinity`, matched case insensitively -- i.e. every spelling any
 * printf can emit for a non finite double, and the same set strtod() accepts --
 * and the word must END there. `nancy` is therefore NOT a value line and still
 * terminates the point: the predicate's whole job is to tell a value from a
 * header or from junk, the only reason to admit a bare word at all is that it
 * is literally what a C library prints for a non finite double, and `nancy` is
 * not one of those spellings. Admitting it would only let my_atof() store its
 * 0.0 as a fabricated sample -- exactly the failure bound 2 exists to stop.
 * `1.#INF` and `-1.#IND` (MSVC) need no rule: they start with a digit.
 *
 * What such a line STORES is unchanged and deliberately so: my_atof()
 * (src/util.c) has never parsed these words and returns 0.0 for them, which is
 * what the reader has always recorded. (Measured: the two sscanf-validated
 * paths in read_raw_ascii_point() -- a point's first, index-bearing line and
 * the `re,im` pair of an `ac` line -- do store a real non finite, because
 * scanf's %lf accepts the same spellings strtod() does; only the fast my_atof()
 * continuation path flattens them to 0. That inconsistency predates this
 * change.) Making the my_atof() path agree would need strtod() here and would
 * change what every consumer of raw->values sees -- min/max, dB, the viewer's
 * autoscale; that is a separate decision, not part of a bounds fix.
 *
 * ngspice-46 on this box emits all four of `inf`, `-inf`, `nan`, `-nan` into an
 * ASCII raw (`set filetype=ascii` + `write`, from `1e300*1e300`, `ln(0)` and
 * `inf-inf`), so this is not a hypothetical foreign-writer case.
 */
static int raw_ascii_number_line(const char *line)
{
  const char *p = line;
  int n;
  while(SPC(*p)) p++;
  if(*p == '+' || *p == '-') p++;
  if(DGT(*p) || (*p == '.' && DGT(p[1]))) return 1;
  if((n = raw_ascii_kw(p, "nan")) != 0) {
    p += n;
    if(*p == '(') { /* glibc/C99 nan(n-char-sequence): take it only if closed */
      const char *q = p + 1;
      while(*q && *q != ')' && *q != '\n' && *q != '\r') q++;
      if(*q != ')') return 0;
      p = q + 1;
    }
  } else if((n = raw_ascii_kw(p, "inf")) != 0) {
    p += n;
    p += raw_ascii_kw(p, "inity"); /* C99 spells it both ways */
  } else {
    return 0;
  }
  /* the word must end here -- `nancy` and `information` are not values */
  return !(isalnum((unsigned char)*p) || *p == '_');
}

/* Read one ascii data point (the lines of a `Values:` block belonging to one
 * point) into tmp[], which holds `maxvars` doubles -- `rawvars` at both call
 * sites. Returns the number of doubles written; anything != maxvars means the
 * point is SHORT and the caller must treat it as a read failure (issue 0213).
 *
 * Issue 0213: this used to take tmp[] without its capacity and to end a point
 * only on an empty line or EOF. An otherwise well formed rawfile that merely
 * lacks the blank separator between points therefore kept appending the NEXT
 * point's values past the end of the my_calloc(rawvars) buffer, wrecking the
 * allocator metadata: `xschem raw read <f> tran` reported success and the
 * process then died in free_rawfile() with "double free or corruption (out)"
 * -- SIGABRT, taking the editor and any unsaved work with it.
 *
 * Two bounds now end a point, besides the empty line and EOF:
 *
 *  1. tmp[] is full. `ac` writes two doubles per line (real, imag), so a line
 *     may only be started while two slots are left: `lines + 1 >= maxvars`.
 *     On a full point we look at the next line: the expected blank separator is
 *     consumed, anything else is pushed back with xfseek() so that the next
 *     point -- or, at the end of a block, read_dataset()'s header scan -- sees
 *     it. DECISION (2026-08-09, issue 0213 was ambiguous here): that pushback
 *     makes a separator-less block THIS FUNCTION READS come out correctly
 *     rather than be rejected. Its points are complete; only the separators are
 *     missing, and the crash is cured by the bound, not by refusing the file.
 *     Refusing it would also regress the pre-count pass below, which must be
 *     able to walk the same points twice.
 *     The claim stops there, and deliberately: a separator-less block that this
 *     reader SKIPS rather than reads is still broken, because
 *     skip_raw_ascii_points() above walks to a blank line and there is none to
 *     find. So a separator-less OP plot ahead of the wanted transient one still
 *     costs the whole read. That is a pre-existing defect of the skip, filed as
 *     doc/claude/issues/0300-*.md and NOT fixed here -- an attempt was reverted
 *     the same day for over-skipping into the next plot. See its comment.
 *
 *  2. a line that does not start a number. Only the FIRST line of a point was
 *     ever validated (sscanf "%d %lf"); continuation lines went straight to
 *     my_atof(), which returns 0.0 for "Plotname:" as happily as for "0.0". A
 *     stray header line or a block truncated mid-point now ends the point --
 *     short, hence a read failure -- instead of being stored as zeroes.
 *
 * Cost: one ftell per POINT (and a seek only on a file that is missing
 * separators), never one per line, so the hot path is unchanged.
 */
static int read_raw_ascii_point(int ac, double *tmp, int maxvars, FILE *fd)
{
  char line[1024];
  int lines = 0;
  double d, id; /* id = imaginary part for AC */
  int p;
  #ifdef __unix__
    long filepos;
  #else
    __int3264 filepos;
  #endif

  if(maxvars <= 0) return 0;
  while(1) {
    /* bound 1: tmp[] is full (issue 0213) */
    if(ac ? (lines + 1 >= maxvars) : (lines >= maxvars)) {
      filepos = xftell(fd);
      if(fgets(line, 1024, fd) && !raw_ascii_blank_line(line)) {
        xfseek(fd, filepos, SEEK_SET); /* not our separator: hand it back */
      }
      dbg(1, "read_raw_ascii_point(): point complete (%d values) --> return\n", lines);
      break;
    }
    if(!fgets(line, 1024, fd)) {
      dbg(1, "premature end of ascii block\n");
      return lines;
    }
    if(raw_ascii_blank_line(line)) {
      dbg(1, "found empty line --> return\n");
      break;
    }
    /* bound 2: a non numeric line ends the point (issue 0213) */
    if(!raw_ascii_number_line(line)) {
      dbg(1, "non numeric line in ascii data block --> return\n");
      return lines;
    }
    if(lines == 0) {
      if(ac) {
        if(sscanf(line,"%d %lf,%lg", &p, &d, &id) != 3) {
          dbg(1, "missing field on first line of ascii data block\n");
          return lines;
        }
        tmp[lines] = d;
        lines++;
        tmp[lines] = id;
      } else {
        if(sscanf(line,"%d %lf", &p, &d) != 2) {
          dbg(1, "missing field on first line of ascii data block\n");
          return lines;
        }
        tmp[lines] = d;
      }
    } else {
      if(ac) {
        if(sscanf(line,"%lf,%lf", &d, &id) != 2) {
          dbg(1, "missing field of ascii data block\n");
          return lines;
        }
        tmp[lines] = d;
        lines++;
        tmp[lines] = id;
      } else {
        #if 0
        if(sscanf(line,"%lf", &d) != 1) {
          dbg(1, "missing field of ascii data block\n");
          return lines;
        }
        tmp[lines] = d;
        #else /* faster */
        tmp[lines] = my_atof(line);
        #endif
      }
    }
    lines++;
  }
  dbg(1, "read_raw_ascii_point() return %d\n", lines);
  return lines;
}

/* SPICE RAWFILE ROUTINES */
/* read the ascii / binary portion of a ngspice raw simulation file
 * data layout in memory arranged to maximize cache locality
 * when looking up data
 * returns 1 if the block was read, 0 if it is malformed (issue 0213): a data
 * block that does not deliver rawvars values per point is a read FAILURE, not a
 * warning, so no half populated dataset is reported as success.
 */
static int read_raw_data_block(int binary, FILE *fd, Raw *raw, int ac)
{
  int i, p, v;
  double *tmp;
  int offset = 0;
  #ifdef __unix__
    long filepos;
  #else
    __int3264 filepos;
  #endif
  int npoints;
  int rawvars;
  int res = 1;

  if(!raw || !raw->npoints) {
    dbg(0, "read_raw_data_block() no raw struct allocated\n");
    return 0;
  }
  rawvars = raw->nvars;

  /* we store 4 variables (mag, phase, real and imag) but raw file has only real and imag */
  if(ac) rawvars >>= 1;
  /* issue 2302: a complex block is stored four columns a variable: the walk below steps
   * by four over raw->values and reads two values a step from the read buffer. That holds
   * only for a table sized by the complex rule, which read_dataset() applies where it reads
   * the count. A header that says complex AFTER its count, or a later dataset that says
   * complex over the table of the first one, arrives here with a count that is no multiple
   * of four; the walk then leaves both arrays. Such a block is malformed: both callers
   * drop it (a first dataset is freed, earlier datasets are kept). */
  if(ac && (raw->nvars & 3)) {
    dbg(0, "read_raw_data_block(): complex data block over a table of %d columns, malformed raw file\n",
        raw->nvars);
    return 0;
  }
  if(rawvars <= 0) {
    dbg(0, "read_raw_data_block(): no variables in data block\n");
    return 0;
  }
  /* read buffer */
  tmp = my_calloc(_ALLOC_ID_, rawvars, (sizeof(double) ));

  /* if sweep1 and sweep2 are given calculate actual npoints that will be loaded */
  npoints = raw->npoints[raw->datasets];
  if(!(raw->sweep1 == raw->sweep2 && raw->sweep1 == -1.0)) {
    double sweepvar;
    npoints = 0;
    filepos = xftell(fd); /* store file pointer position */
    for(p = 0; p < raw->npoints[raw->datasets]; p++) {
      if(binary) {
        if(fread(tmp, sizeof(double), rawvars, fd) != rawvars) {
           dbg(0, "Warning: binary block is not of correct size\n");
        }
      } else {
        if(read_raw_ascii_point(ac, tmp, rawvars, fd) != rawvars) {
           dbg(0, "Warning: ascii block is not of correct size\n");
           /* issue 0213: stop counting, the block is malformed. The rewind
            * below still runs, so the stream is left where this pass found it
            * and the caller is free to give up cleanly. */
           res = 0;
           break;
        }
      }
      sweepvar = tmp[0];
      if(sweepvar < raw->sweep1 || sweepvar >= raw->sweep2) continue;
      else npoints++;
    }
    xfseek(fd, filepos, SEEK_SET); /* rewind file pointer */
    if(!res) {
      my_free(_ALLOC_ID_, &tmp);
      return 0;
    }
  }
  for(p = 0 ; p < raw->datasets; p++) {
    offset += raw->npoints[p];
  }
  /* allocate storage for binary block, add one data column for custom data plots */
  if(!raw->values) raw->values = my_calloc(_ALLOC_ID_, raw->nvars + 1, sizeof(SPICE_DATA *));
  for(p = 0 ; p <= raw->nvars; p++) {
    my_realloc(_ALLOC_ID_,
       &raw->values[p], (offset + npoints) * sizeof(SPICE_DATA));
  }
  /* read binary block */
  p = 0;
  for(i = 0; i < raw->npoints[raw->datasets]; i++) {
    if(binary) {
      if(fread(tmp, sizeof(double), rawvars, fd) != rawvars) {
        dbg(0, "Warning: binary block is not of correct size\n");
      }
    } else {
      if(read_raw_ascii_point(ac, tmp, rawvars, fd) != rawvars) {
         dbg(0, "Warning: ascii block is not of correct size\n");
         res = 0; /* issue 0213: a short point is a read failure */
         break;
      }
    }
    if(!(raw->sweep1 == raw->sweep2 && raw->sweep1 == -1.0)) {
      double sweepvar = tmp[0];
      if(sweepvar < raw->sweep1 || sweepvar >= raw->sweep2) continue;
    }

    /* assign to xschem struct, memory aligned per variable, for cache locality */
    if(ac) {
      int vv = 0;
      for(v = 0; v < raw->nvars; v += 4) { /*AC analysis: calculate magnitude */
        vv = v >> 1;
        if( v == 0 )  /* sweep var */
          raw->values[v][offset + p] = (SPICE_DATA)sqrt( tmp[vv] * tmp[vv] + tmp[vv + 1] * tmp[vv + 1]);
        else /* magnitude */
          /* avoid 0 for dB calculations */
          if(tmp[vv] == 0.0 && tmp[vv + 1] == 0.0) raw->values[v][offset + p] = 1e-35f;
          else raw->values[v][offset + p] =
                  (SPICE_DATA)sqrt(tmp[vv] * tmp[vv] + tmp[vv + 1] * tmp[vv + 1]);
        /* AC analysis: calculate phase */
        if(tmp[vv] == 0.0 && tmp[vv + 1] == 0.0) raw->values[v + 1] [offset + p] = 0.0;
        else raw->values[v + 1] [offset + p] =
                (SPICE_DATA)(atan2(tmp[vv + 1], tmp[vv]) * 180.0 / XSCH_PI);

        raw->values[v + 2] [offset + p] = (SPICE_DATA)tmp[vv];     /* real part */
        raw->values[v + 3] [offset + p] = (SPICE_DATA)tmp[vv + 1]; /* imaginary part */
      }
    }
    else for(v = 0; v < raw->nvars; v++) {
      raw->values[v][offset + p] = (SPICE_DATA)tmp[v];
    }
    p++;
  }
  /* if sweeep1 and sweep2 are given less points are read */
  if(res) raw->npoints[raw->datasets] = npoints;
  my_free(_ALLOC_ID_, &tmp);
  return res;
}

/* 1244 (item A6-b, issue 1259) -- 1 when a `Variables:` line marks its column
 * `dims=0`, i.e. the simulator wrote a column for a `.save` card it could not
 * satisfy. THE ONE ANCHOR FOR THAT TOKEN, on the raw_header_case_mode() precedent
 * a few hundred lines above: one header key, parsed in one place, with its
 * anchoring rules written beside it rather than spread over the callers.
 *
 * WHY THE RAW'S OWN TYPE FIELD IS THE CARRIER, WHEN THERE IS ONE. An explicit
 * `save @m...[ib]` card the model cannot satisfy yields a dims=0 column of 0.0 --
 * on all 78 devices of the user's own bandgap
 * (doc/claude/code_analysis/1244_op_param_list_measurements.md section 22, spec
 * landmine 11). Downstream the column is a plain 0.0, byte-identical to a
 * transistor that is genuinely off, so no consumer can tell them apart. Here they
 * are still distinguishable, and this is the last place they are.
 *
 * ANCHORING, and it is three rules, not one:
 *   - the type is the THIRD tab-separated field of the line (`\t<idx>\t<name>\t
 *     <type>`), the same shape the sscanf below reads the first two out of, so a
 *     `dims=0` inside a VECTOR NAME cannot be mistaken for the marker;
 *   - the token must be `dims=0` exactly: ngspice writes a real dimension list as
 *     `dims=2,3`, so a following digit or comma means a shaped vector, not an
 *     empty one;
 *   - a line with fewer than three fields carries no type and is never absent.
 *
 * IT IS NOT THE ONLY FLAVOUR OF THE TRAP, AND NOT THE ONE src/xschem.tcl:3854
 * PRODUCES. Measured 2026-09-02 against ngspice 45.2, not assumed: ngspice's batch
 * `-r <file>` writer -- which is what the shipped simulate command runs -- emits
 * the SAME unsatisfiable save card as a plain `current` column of 0.0 with NO
 * dims=0 token at all, warning `unrecognized variable` on stderr instead, which
 * xschem never reads; so a `.options savecurrents` run through it STILL
 * declutters. A genuinely zero-LENGTH vector makes `write` refuse the whole plot
 * and produce no raw. Issues 1263 and 1264. This closes the `.control`+`write`
 * flavour only; item B1 inherits the rest through raw_vector_absent(), which is
 * the one seam. */
static int raw_line_dims_zero(const char *line)
{
  const char *p;
  int tabs = 0;
  if(!line) return 0;
  for(p = line; *p && tabs < 3; ++p) {
    if(*p == '\t') ++tabs;
  }
  if(tabs < 3) return 0;
  for(; *p; ++p) {
    if(*p != 'd' || strncmp(p, "dims=0", 6)) continue;
    if(p[6] == ',' || (p[6] >= '0' && p[6] <= '9')) continue;
    return 1;
  }
  return 0;
}

/* 1244 (item A6-b, issue 1259) -- THE SEAM, and the ONE reader of dims0[]
 * (invariant I1). Item B1's backend seam inherits it rather than building a second
 * detector: "a zero-length or dims=0 vector is ABSENT, not zero" is already B1's
 * stated rule, and two independent answers to one question is how issue 1252 became
 * issue 1260.
 *
 * THREE STATES, AND THIS PREDICATE SEPARATES THE FIRST TWO. (1) ABSENT -- no
 * column at all, or one the simulator did not compute -- renders BLANK, invariant
 * I3: a plausible wrong number on a schematic is worse than none.
 * (2) A REAL COMPUTED 0.0 renders 0 and still counts as an OP number: a transistor
 * that is off has id = 0 and that is a measurement, not a hole. (3) a normal value.
 * Collapsing (1) and (2) toward `absent` hides real zeros from a user reading a
 * cut-off device; collapsing them toward `present` is the defect being fixed. */
int raw_vector_absent(Raw *raw, int idx)
{
  int absent;
  if(!raw || !raw->dims0) return 0;
  if(idx < 0 || idx >= raw->nvars) return 0;
  absent = raw->dims0[idx] ? 1 : 0;
  dbg(2, "raw_vector_absent(): idx=%d absent=%d\n", idx, absent);
  return absent;
}

/* parse ascii raw header section:
 * returns: 1 if dataset and variables were read.
 *          0 if transient sim dataset not found
 *         -1 on EOF
 * Typical ascii header of raw file looks like:
 *
 * Title: **.subckt poweramp
 * Date: Thu Nov 21 18:36:25  2019
 * Plotname: Transient Analysis
 * Flags: real
 * No. Variables: 158
 * No. Points: 90267
 * Variables:
 *         0       time    time
 *         1       v(net1) voltage
 *         2       v(vss)  voltage
 *         ...
 *         ...
 *         155     i(v.x1.vd)      current
 *         156     i(v0)   current
 *         157     i(v1)   current
 * Binary:
 */
static int read_dataset(FILE *fd, Raw **rawptr, const char *type, int no_warning)
{
  int variables = 0, i, done_points = 0;
  char *line = NULL, *varname = NULL, *lowerline = NULL;
  int n = 0, done_header = 0, ac = 0;
  int d0 = 0; /* 1244 (item A6-b): the `dims=0` marker of the Variables: line in hand */
  /* npoints/nvars are set by the `No. Points:`/`No. Variables:` header lines,
   * which a malformed file need not carry -- a `Values:`/`Binary:` line before
   * either of them reaches the block handlers below with both still unset.
   * They are then read UNCONDITIONALLY, on every path: by the four dbg() calls
   * (dbg() is a function in util.c, not a macro, so its varargs are evaluated
   * whatever the debug level), by skip_raw_ascii_points(npoints, ...) and by
   * `xfseek(fd, nvars * npoints * sizeof(double), SEEK_CUR)`, which seeks by an
   * indeterminate amount. That is a genuine uninitialised read that predates
   * this change; the initialisers are KEPT for it, not for anything the issue
   * 0213 fix added (issue 0213 review, 2026-08-09). */
  int exit_status = 0, npoints = 0, nvars = 0;
  int dbglev=1;
  int seen_plotname = 0;
  /* issue 1657 -- which plot answers "op". The rule and what it leaves alone
   * are written above the `integrated noise` arm below. */
  int op_asked = 0;     /* the caller ASKED for "op": `type` as given on entry */
  int integ_is_op = 1;  /* an Integrated Noise plot answers "op" in this pass */
  int integ_held = 0;   /* this pass met one and held it back */
  int taken = 0;        /* this pass took a plot */
  /* issue 2146 -- which plot answers "noise". The rule is written above the
   * `integrated noise` arm below, under the one of issue 1657. */
  int noise_asked = 0;    /* the caller ASKED for "noise": `type` as given on entry */
  int integ_is_noise = 1; /* an Integrated Noise plot answers "noise" wherever it stands in this pass */
  /* the caller named NO type. Remembered here, on entry, because `type` is
   * overwritten below by the first plot the file holds. */
  int untyped = (type == NULL || !type[0]);
  int totals_now = 0;   /* the plot in hand is the noise totals, taken as "op" by an untyped read */
  int hdr_case_mode_on_entry;
  #ifdef __unix__
    long startpos;
  #else
    __int3264 startpos;
  #endif
  const char *sim_type = NULL;
  Raw *raw;

  if(!rawptr) {
    dbg(0, "read_dataset(): NULL rawptr given\n");
    return 0;
  }
  raw = *rawptr;
  if(!raw) {
    dbg(0, "read_dataset(): no raw struct allocated\n");
    return 0;
  }
  dbg(1, "read_dataset(): type=%s\n", type ? type : "<NULL>");
  if(type) {
    if(!my_strcasecmp(type, "spectrum")) type = "ac";
    else if(!my_strcasecmp(type, "sp")) type = "ac";
  }
  if(type && !strcmp(type, "op")) {
    op_asked = 1;
    integ_is_op = 0;
  }
  if(type && !strcmp(type, "noise")) {
    noise_asked = 1;
    integ_is_noise = 0;
  }
  hdr_case_mode_on_entry = raw->hdr_case_mode;
  startpos = xftell(fd);
  read_dataset_pass:
  while((line = my_fgets(fd, NULL))) {
    my_strdup2(_ALLOC_ID_, &lowerline, line);
    strtolower(lowerline);
    /* Has any plot started yet? Only the casemode branch below needs this, to
     * tell a FILE-level `Option:` line (there is no plot above it) from one
     * that belongs to a particular plot. Set here rather than in the eight
     * Plotname: branches so there is one place to read and one to break. */
    if(!strncmp(line, "Plotname:", 9)) seen_plotname = 1;

    /* after this line comes the ascii or binary blob made of nvars * npoints * sizeof(double) bytes */
    if(!strcmp(line, "Values:\n") || !strcmp(line, "Values:\r\n")) {
      if(sim_type) {
        my_strdup(_ALLOC_ID_, &raw->sim_type, sim_type);
        done_header = 1;
        dbg(dbglev, "read_dataset(): read binary block, nvars=%d npoints=%d\n", nvars, npoints);
        if((double)nvars * (double)npoints > (double)INT_MAX) { /* issue 2146: see the `No. Variables:` arm */
          dbg(0, "read_dataset(): WARNING (block of %d x %d values): malformed raw file, aborting\n", nvars, npoints);
          exit_status = 0;
          goto read_dataset_refused;
        }
        if(!read_raw_data_block(0, fd, raw, ac)) {
          /* issue 0213: a malformed ascii `Values:` block is a read FAILURE.
           * Leave exit_status as it is (same rule as the nvars mismatch below):
           * 0 if nothing was read yet, so free_rawfile() at the end of this
           * function discards the half populated Raw and `xschem raw read`
           * returns 0; 1 if earlier datasets read cleanly, which are kept.
           * raw->datasets is NOT incremented, so the bad dataset is invisible. */
          dbg(0, "read_dataset(): malformed ascii data block, aborting\n");
          break;
        }
        raw->datasets++;
        exit_status = 1;
        if(totals_now && !strcmp(sim_type, "op")) raw->totals_as_op = 1; /* issue 1657 */
      } else {
        dbg(dbglev, "read_dataset(): skip ascii block, nvars=%d npoints=%d\n", nvars, npoints);
        /* skip ascii block */
        skip_raw_ascii_points(npoints, fd);
      }
      sim_type = NULL; /* ready for next header */
      totals_now = 0;
      done_points = 0;
      ac = 0;
    }

    /* after this line comes the binary blob made of nvars * npoints * sizeof(double) bytes */
    else if(!strcmp(line, "Binary:\n") || !strcmp(line, "Binary:\r\n")) {
      if(sim_type) {
        my_strdup(_ALLOC_ID_, &raw->sim_type, sim_type);
        done_header = 1;
        dbg(dbglev, "read_dataset(): read binary block, nvars=%d npoints=%d\n", nvars, npoints);
        if((double)nvars * (double)npoints > (double)INT_MAX) { /* issue 2146: see the `No. Variables:` arm */
          dbg(0, "read_dataset(): WARNING (block of %d x %d values): malformed raw file, aborting\n", nvars, npoints);
          exit_status = 0;
          goto read_dataset_refused;
        }
        if(!read_raw_data_block(1, fd, raw, ac)) {
          /* same as the ascii case above. The binary reader itself is bounded by
           * rawvars and still only warns on a short fread, so this fires only on
           * a missing npoints array or a variable-less block -- both of which
           * used to be reported as a successful read with no data behind it. */
          dbg(0, "read_dataset(): malformed binary data block, aborting\n");
          break;
        }
        raw->datasets++;
        exit_status = 1;
        if(totals_now && !strcmp(sim_type, "op")) raw->totals_as_op = 1; /* issue 1657 */
      } else {
        dbg(dbglev, "read_dataset(): skip binary block, nvars=%d npoints=%d\n", nvars, npoints);
        /* issue 2146: the two counts are checked where they are read (below),
         * so neither is negative here; a product that the seek's arithmetic
         * cannot hold is a header that lies and refuses the read (what this
         * read took is given back; the tables loaded before it stay, as they
         * did when the seek went astray). The block is stepped over forwards,
         * never backwards; a count of 0 steps over nothing, as it always did. */
        if((double)nvars * (double)npoints > (double)INT_MAX) {
          dbg(0, "read_dataset(): WARNING (block of %d x %d values): malformed raw file, aborting\n", nvars, npoints);
          exit_status = 0;
          goto read_dataset_refused;
        }
        xfseek(fd, nvars * npoints * sizeof(double), SEEK_CUR); /* skip binary block */
      }
      sim_type = NULL; /* ready for next header */
      totals_now = 0;
      done_points = 0;
      ac = 0;
    }
    else if(!strncmp(line, "Flags:", 6) && strstr(lowerline, "complex")) {
      ac = 1;
    }
    /* if type is given (not NULL) choose the simulation that matches type, else take the first one */
    /* if sim_type is set skip all datasets that do not match */
    else if(!strncmp(line, "Plotname:", 9) && strstr(lowerline, "transient analysis")) {
      if(!type) type = "tran";
      if(!strcmp(type, "tran")) sim_type = "tran";
      dbg(dbglev, "read_dataset(): tran sim_type=%s\n", sim_type ? sim_type : "<NULL>");
    }
    else if(!strncmp(line, "Plotname:", 9) && strstr(lowerline, "dc transfer characteristic")) {
      if(!type) type = "dc";
      if(!strcmp(type, "dc")) sim_type = "dc";
      dbg(dbglev, "read_dataset(): dc sim_type=%s\n", sim_type ? sim_type : "<NULL>");
    }
    else if(!strncmp(line, "Plotname:", 9) && strstr(lowerline, "noise spectral density curves")) {
      if(!type) type = "noise";
      if(!strcmp(type, "noise")) sim_type = "noise";
      dbg(dbglev, "read_dataset(): noise sim_type=%s\n", sim_type ? sim_type : "<NULL>");
    }
    else if(!strncmp(line, "Plotname:", 9) && strstr(lowerline, "operating point")) {
      if(!type) type = "op";
      if(!strcmp(type, "op")) sim_type = "op";
      dbg(dbglev, "read_dataset(): op sim_type=%s\n", sim_type ? sim_type : "<NULL>");
    }
    /* ISSUE 1657 -- WHICH PLOT ANSWERS "op".
     *
     * Besides the plots whose name holds `operating point`, this one reads
     * back as "op": the one-point totals of a noise analysis (upstream users
     * annotate the totals through `xschem annotate_op`, which asks for "op").
     * This arm used to say yes to every caller, so the answer depended on
     * FILE ORDER: a deck that
     * runs its operating point after its noise analysis -- ASE-L's does
     * whenever the per-device requests ride inside `.control` (issue 0964) --
     * writes the totals first, a caller asking for "op" was handed them, and
     * the operating point itself was dropped further down at the
     * variable-count mismatch. `xschem annotate_op` then published no node
     * voltage, and an expression over the operating point had nothing to read.
     *
     * THE RULE. For a caller that ASKED for "op" (`op_asked`: the type argument
     * as given on entry) this plot answers only when the pass took no other
     * plot. Such a caller's first pass holds every Integrated Noise plot back
     * (`integ_held`) and its block is skipped like that of a plot of another
     * type. A pass that reaches the end of the file having taken nothing and
     * held one back is run again from where it began, with this arm answering
     * as it always did: see the block after the loop.
     *
     * "Took no other plot" is "the file holds no `Operating Point` plot" for
     * every plot name a simulator writes, because the arm above takes each of
     * those for such a caller -- ON A FILE WHOSE BLOCKS THIS FUNCTION CAN STEP
     * OVER. There is one kind it cannot, ACCEPTED HERE AND NOT CURED: an ascii
     * `Values:` block whose lines end CRLF. skip_raw_ascii_points() looks for
     * an LF-only blank line (issue 0300), so the skip of the held totals'
     * block runs to the end of the file, the pass takes nothing, and the
     * second pass hands the caller the totals although an operating point
     * stands behind them -- the answer such a file had before this rule. The
     * cure is issue 0300's skip and not this arm. A `Binary:` block is stepped
     * over by its size, so a binary file is read right whatever its header's
     * line ends, and an operating point standing FIRST is taken before any
     * skip in either form.
     *
     * The one other way to be taken is the plot-name arm below, by a plot
     * whose whole name is the word the caller asked for; a file holding one of
     * those and no `Operating Point` plot no longer has its totals read beside
     * it. With the totals standing first such a file used to answer with the
     * totals, and answers with that plot now (the `named` cells of band M
     * hold it).
     *
     * A FILE THAT IS ALREADY LOADED. extra_rawfile() switches to a table it
     * holds under the type asked for and does not call this function. A read
     * that names no type stores a totals-first file under "op" (the first
     * item below), so such a table used to answer every later request for the
     * operating point with the totals. This function now MARKS that table
     * (`Raw.totals_as_op`, set where the plot's block is read, so it is on
     * the table only when the totals were really taken, as the first dataset
     * or appended to an operating point of the same variable count), and a
     * request whose own words named "op" reads the file again when it meets
     * the mark: the read arm of extra_rawfile(). The user's ruling of
     * 2026-11-21. A table this function builds for a caller that named a
     * type is never marked, and a file with no `Integrated Noise` plot can
     * never be: for those files nothing moved. What is NOT reached, because
     * no read is asked for: `xschem raw switch`, `xschem raw switch_back`, a
     * select or a graph that names no type. They show a marked table as it
     * stands (issue 1657's list).
     *
     * DELIBERATELY UNCHANGED:
     *  - a read that names no type (`type` NULL on entry) takes the first plot
     *    of the file and every later one of that plot's type, this one
     *    included, in every order;
     *  - a read asking for "noise" was left as it was by issue 1657 (this
     *    plot and the spectral density curves alike, first in file order) and
     *    has had a rule of its own since issue 2146: see below;
     *  - a file that holds no operating point, and no plot named after the
     *    type (above), still answers "op" with the totals;
     *  - the multi-point promotion of "op" to "dc", the casemode rules, issue
     *    0213's malformed-block rules and the mismatch rule.
     *
     * A CONSEQUENCE, stated rather than hidden: with the operating point FIRST
     * the totals used to arrive as a second "op" dataset, meet the mismatch
     * rule, and END the read there. They are skipped now and the read goes on,
     * so a later `Operating Point` plot of the same file is read as a further
     * dataset, under the mismatch rule like any other, where it used to be
     * lost.
     *
     * AND WHAT THE READ GOING ON COSTS A FILE WITH A DAMAGED HEADER. A header
     * line that cannot be read (`No. of Data Rows :`, `No. Variables:` or
     * `No. Points:` holding no number) refuses the whole file and clears every
     * loaded database, in a plot this function skips as in one it takes. While
     * the read ended at the totals, such a line standing behind them -- in the
     * totals' own header after its `No. Variables:` line, or in any later
     * plot -- was never met: the caller was given the operating point and what
     * was loaded stayed loaded. It is met now, so that file is refused and the
     * databases loaded before it are gone. With the totals FIRST and a damaged
     * `No. Points:` line in the operating point's header the totals used to
     * answer; that read is refused now and clears the databases too, as a read
     * of that operating point alone always did. Rows (each drives a `No. Points:`
     * line): the files op_inb, op_in_nsb and in_opb of band M and its M-wipe
     * rows; op_trb there is the same refusal on a file that holds no totals,
     * where nothing moved.
     *
     * Fenced by band M of tests/headless/test_raw_ascii_point_bounds.tcl.
     *
     * ISSUE 2146 -- WHICH PLOT ANSWERS "noise".
     *
     * A read asking for "noise" used to be given this plot and the spectral
     * density curves alike, first in file order, and the second of the two was
     * dropped at the variable-count mismatch. A deck that writes the plot the
     * analysis leaves current and then steps back -- ASE-L's does -- writes
     * the totals FIRST, so such a read was handed one point of totals and no
     * spectrum: the Waveform Viewer said the file holds one point and drew
     * nothing.
     *
     * THE RULE. For a caller that ASKED for "noise" (`noise_asked`: the type
     * argument as given on entry), a totals plot that stands before the first
     * plot the pass takes is held back (`integ_held`) and its block is skipped
     * like that of a plot of another type; the spectral density curves behind
     * it are then the first plot taken. In such a file -- one whose totals
     * stand before its spectra -- every later totals plot is held back too,
     * so a file that holds several noise runs gives the spectra of each as a
     * dataset of its own, as it gives the sweeps of several AC or transient
     * runs. A pass that reaches the end of the file having taken nothing and
     * held totals back is run again from where it began with this arm
     * answering as it always did (the block after the loop), so a file that
     * holds totals and no spectrum still answers "noise" with the totals.
     *
     * WHAT IS LEFT AS IT WAS, on purpose:
     *  - a file whose curves stand FIRST: once the pass has taken a plot
     *    (`taken`) with no totals held back, this arm answers as it always
     *    did, to the last consequence. The totals behind the curves meet the
     *    mismatch rule and END the read there (or, with as many variables as
     *    the curves, are appended as a further dataset); a second run of such
     *    a file is not read and a header that stands behind those totals is
     *    not met;
     *  - a read that names no type: `noise_asked` is 0 for it even when the
     *    file's first plot makes its type "noise";
     *  - a read asking for any other type, and every rule of issue 1657.
     *
     * CONSEQUENCES, stated rather than hidden (each is issue 1657's, met by a
     * noise read of a totals-first file now):
     *  - the read goes on behind the spectra, so every later header of the
     *    file is met. A header line that cannot be read (`No. Points:` holding
     *    no number, or a count that lies: see the `No. Variables:` arm), in
     *    the spectrum's own header or in a later plot, used to stand behind
     *    the mismatch and was never met: the totals answered. It is met now,
     *    the file is refused and every loaded database is cleared, as a read
     *    of that spectrum alone always did. A `casemode` line inside the held
     *    totals' header belongs to a plot that is not taken and is not
     *    recorded;
     *  - the held totals' own counts size the step over their block: a count
     *    that lies there (negative, or a product the seek cannot hold) is
     *    refused where it is read or at the step, never followed backwards;
     *  - a plot whose whole name is the word `noise` (the plot-name arm below)
     *    is taken where the totals standing before it used to answer;
     *  - totals whose ascii block is damaged used to refuse the read; they are
     *    stepped over now and the spectrum behind them is read. An ascii block
     *    with CRLF line ends cannot be stepped over (issue 0300): the pass
     *    takes nothing and the totals answer, as before;
     *  - a spectrum whose block is cut short used to stand behind the totals'
     *    answer; it is read now as a spectrum that stands first always was:
     *    an ascii block is refused, a binary block is read at its header's
     *    count with the points that are not in the file made up (issue 0299,
     *    which is the user's to rule and is not touched here).
     *
     * Fenced by the noise cells of band M (kind `spectra`) of
     * tests/headless/test_raw_ascii_point_bounds.tcl and by
     * tests/headless/test_raw_noise_read_2146.tcl. */
    else if(!strncmp(line, "Plotname:", 9) && strstr(lowerline, "integrated noise")) {
      if(!type) type = "op";
      else if(!strcmp(type, "noise")) {
        if(integ_is_noise || (taken && !integ_held)) sim_type = "noise";
        else integ_held = 1; /* issue 2146: the totals of a file whose totals stand before its spectra */
      }
      if(!strcmp(type, "op")) {
        if(integ_is_op) {
          sim_type = "op";
          if(untyped) totals_now = 1; /* marks the table once the block is read */
        }
        else integ_held = 1;
      }
      dbg(dbglev, "read_dataset(): op sim_type=%s\n", sim_type ? sim_type : "<NULL>");
    }
    else if(!strncmp(line, "Plotname:", 9) &&
            ( strstr(lowerline, "ac analysis") ||
              strstr(lowerline, "spectrum") ||
              strstr(lowerline, "sp analysis")) ) {
      ac = 1;
      if(!type) type = "ac";
      if(!strcmp(type, "ac")) sim_type = "ac";
      dbg(dbglev, "read_dataset(): ac sim_type=%s\n", sim_type ? sim_type : "<NULL>");
    }
    else if(!strncmp(line, "Plotname:", 9)) {
      char name[PATH_MAX];
      char *ptr;
      my_strncpy(name, line + 10, S(name));
      ptr = strchr(name ,'\n');
      if(ptr) *ptr = '\0';
      if(name[0]) {
        if(!type) type = name;
        if(!strcmp(type, name)) sim_type = name;
        dbg(dbglev, "read_dataset(): sim_type=%s\n", sim_type ? sim_type : "<NULL>");
      }
    }
    /* SOURCE 2 OF THE MODE RESOLUTION -- the `Option: casemode=<mode>` header
     * line (casemode item 3, DECISIONS.md B2a). raw_header_case_mode() owns the
     * parse and its three anchoring rules; here we only decide WHICH line wins.
     *
     * The FIRST casemode line anywhere in the file's headers wins. Upstream
     * emits exactly one, but in two PLACES -- immediately after `Plotname:` in
     * the session's own file, and after `No. Points:` in a copy -- so a line-5
     * check would miss the second (RESPONSE.md sections 1(b) and 2). Matching
     * the key anywhere in the header covers both, and covers the misplaced
     * before-`Plotname:` position too. A second, DISAGREEING line is ignored
     * and said out loud: a header can carry more than one of a key (the repro's
     * hdr_cmd.raw carries two `Command:` lines), and letting a later line win
     * would let an appended one overrule the writer.
     *
     * IT MUST BE THIS DATASET'S LINE. An earlier revision stamped any casemode
     * line in the file, on the premise that "every dataset in one raw was
     * written by one session in one mode". THAT PREMISE IS FALSE and ngspice's
     * own writer contradicts it: rawfile.c:204 emits the casemode line only for
     * `!pl->pl_fromfile`, while rawfile.c:222/262 re-emit a from-file plot's own
     * `Option: casemode=` out of pl_env -- so `write all.raw <a plot loaded from
     * a preserve file> <this session's fold plot>` really does produce two
     * DISAGREEING lines in one file. Stamping the first of them reported, at
     * source rank 2, the mode of a dataset the user did not load.
     *
     * So the line is attributed the way its neighbours (`No. of Data Rows :`,
     * `No. Variables:`, `No. Points:`) attribute theirs: `sim_type` is set only
     * inside the dataset being loaded. The one exception is a line that arrives
     * BEFORE ANY `Plotname:` -- there is no plot for it to belong to, it is the
     * file's own, and it is one of the two positions upstream actually emits
     * (RESPONSE.md section 1(b)); `sim_type` is still NULL there.
     *
     * The branch test is DELIBERATELY the loose `strstr`, not the anchored
     * `strncmp` the parse needs: raw_header_case_mode() owns the anchor, and it
     * has to be the only place that does. With the anchor stated twice, either
     * copy alone still refuses `Title: Option: casemode=distinguish`, so the
     * check written to catch a lost anchor passes with one of the two deleted
     * -- measured, the whole suite stayed ALL PASS with the parser's anchor
     * removed. One authority, one sabotage, one red check (CS53b, CS53c). */
    else if(strstr(line, "Option:")) {
      int hm = (sim_type || !seen_plotname) ? raw_header_case_mode(line) : -1;
      if(hm > RAW_CASE_UNKNOWN) {
        if(raw->hdr_case_mode == RAW_CASE_UNKNOWN) {
          raw->hdr_case_mode = hm;
          dbg(dbglev, "read_dataset(): header records casemode=%s\n", raw_case_mode_word(hm));
        } else if(raw->hdr_case_mode != hm) {
          dbg(0, "read_dataset(): a second `Option: casemode=%s` disagrees with the "
                 "first (%s); the first is kept\n",
                 raw_case_mode_word(hm), raw_case_mode_word(raw->hdr_case_mode));
        }
      }
    }
    /* points and vars are needed for all sections (also ones we are not interested in)
     * to skip binary blobs */
    else if(!strncmp(line, "No. of Data Rows :", 18)) {
      /* array of number of points of datasets (they are of varialbe length) */
      n = sscanf(line, "No. of Data Rows : %d", &npoints);
      if(n >= 1 && npoints < 0) n = 0; /* issue 2146: a count that lies is a count that cannot be read */
      if(n < 1) {
        dbg(0, "read_dataset(): WARNING (No. of Data Rows): malformed raw file, aborting, line:\n%s\n", line);
        extra_rawfile(3, NULL, NULL, -1.0, -1.0);
        /* free_rawfile(rawptr, 0, 0); */
        exit_status = 0;
        goto read_dataset_done;
      }
      if(sim_type) {
        my_realloc(_ALLOC_ID_, &raw->npoints, (raw->datasets+1) * sizeof(int));
        raw->npoints[raw->datasets] = npoints;
        /* multi-point OP is equivalent to a DC sweep. Change  sim_type */
        if(raw->npoints[raw->datasets] > 1 && !strcmp(sim_type, "op") ) {
          sim_type = "dc";
        }
      }
      done_points = 1;
    }
    else if(!strncmp(line, "No. Variables:", 14)) {
      int multiplier = 1;
      n = sscanf(line, "No. Variables: %d", &nvars);
      dbg(dbglev, "read_dataset(): nvars=%d\n", nvars);
      /* ISSUE 2146 -- A COUNT THAT LIES. The counts of a header size a buffer
       * (a plot that is taken) or a seek (a plot that is stepped over: one of
       * another type, or the totals that issues 1657 and 2146 hold back). A
       * NEGATIVE count of variables or of points (the two lines below), and
       * a count of variables beyond what the four columns of a complex
       * variable can index, used to end in a seek BACKWARDS that read the
       * same header for ever, in a dead process, or in a table of -5 points.
       * They are refused here as a line that holds no number is, for a plot
       * that is taken and for one that is stepped over.
       *
       * A count of 0 is no such lie. 0 points: the plot is a dataset of no
       * points (a simulator writes that count for a run that was stopped),
       * or is stepped over. 0 variables in a plot that is stepped over:
       * stepped over, as it always was. 0 variables in a plot that is TAKEN
       * used to be refused at its block when the plot was as empty as its
       * count, and to kill the process when variable lines stood behind the
       * count: it is refused below, once the mismatch rule had its say, and
       * the tables that were loaded stay, as they did.
       *
       * A PRODUCT of the two counts that the reader's own arithmetic cannot
       * hold (more values than INT_MAX) refuses where it is used: at the
       * step over a binary block and before a block that is taken. A count
       * that is only too large for the file, and fits, is left as it was. */
      if(n >= 1 && (nvars < 0 || nvars > INT_MAX / 4)) {
        n = 0;
        nvars = 0;
      }

      if(ac) {
        nvars <<= 1;
        multiplier = 2; /* we store 4 vars (mag, ph, re, im) for each raw file var (re, im) */
      }
      if(raw->datasets > 0  && raw->nvars != nvars * multiplier && sim_type) {
        dbg(0, "Xschem requires all datasets to be saved with identical and same number of variables\n");
        dbg(0, "There is a mismatch, so this and following datasets will not be read\n");
        /* exit_status = 1; */ /* do not set, if something useful has been read keep exit status as is */
        goto read_dataset_done;
      }

      if(n < 1) {
        dbg(0, "read_dataset(): WARNING (No. Variables): malformed raw file, aborting, line:\n%s\n", line);
        extra_rawfile(3, NULL, NULL, -1.0, -1.0);
        /* free_rawfile(rawptr, 0, 0); */
        exit_status = 0;
        goto read_dataset_done;
      }
      if(sim_type && nvars < 1) { /* issue 2146: a taken plot of no variables (the comment above) */
        dbg(0, "read_dataset(): WARNING (No. Variables: 0 in the plot asked for): malformed raw file, aborting\n");
        exit_status = 0;
        goto read_dataset_refused;
      }
      if(sim_type) {
        raw->nvars = nvars;
        if(ac) raw->nvars <<= 1; /* we store mag, phase, real and imag from raw real and imag */
      }
    }
    else if(!done_points && !strncmp(line, "No. Points:", 11)) {
      n = sscanf(line, "No. Points: %d", &npoints);
      if(n >= 1 && npoints < 0) n = 0; /* issue 2146: a count that lies is a count that cannot be read */
      if(n < 1) {
        dbg(0, "read_dataset(): WARNING (No. Points): malformed raw file, aborting, line:\n%s\n", line);
        extra_rawfile(3, NULL, NULL, -1.0, -1.0);
        /* free_rawfile(rawptr, 0, 0); */
        exit_status = 0;
        goto read_dataset_done;
      }
      if(sim_type) {
        my_realloc(_ALLOC_ID_, &raw->npoints, (raw->datasets+1) * sizeof(int));
        raw->npoints[raw->datasets] = npoints;
        /* multi-point OP is equivalent to a DC sweep. Change  sim_type */
        if(raw->npoints[raw->datasets] > 1 && !strcmp(sim_type, "op") ) {
          sim_type = "dc";
        }
      }
    }
    if(sim_type && !done_header && variables) {
      char *ptr;
      /* a complex (AC) table keeps four columns per variable of the file */
      int ac_cols = ac || (sim_type && !strcmp(sim_type, "ac"));
      /* get the list of lines with index and node name */
      if(!raw->names) raw->names = my_calloc(_ALLOC_ID_, raw->nvars, sizeof(char *));
      if(!raw->cursor_b_val) raw->cursor_b_val = my_calloc(_ALLOC_ID_, raw->nvars, sizeof(double));
      /* 1244 (item A6-b) -- one byte per column, beside the value array it qualifies */
      if(!raw->dims0) raw->dims0 = my_calloc(_ALLOC_ID_, raw->nvars, sizeof(char));
      d0 = raw_line_dims_zero(line);
      my_realloc(_ALLOC_ID_, &varname, strlen(line) + 1) ;
      n = sscanf(line, "%*[\t]%d%*[\t]%[^\t]", &i, varname); /* read index and name of saved waveform */
      if(n < 2) {
        dbg(0, "read_dataset(): WARNING (Variables): malformed raw file, aborting, line:\n%s\n", line);
        extra_rawfile(3, NULL, NULL, -1.0, -1.0);
        /* free_rawfile(rawptr, 0, 0); */
        exit_status = 0;
        goto read_dataset_done;
      }
      /* THE INDEX COMES FROM THE FILE, SO IT IS CHECKED BEFORE ANYTHING IS STORED
       * AT IT. names[], cursor_b_val[] and dims0[] hold raw->nvars entries, and
       * a complex table stores four columns per variable of the file (i << 2 to
       * (i << 2) + 3). A record whose index lies outside that range used to be
       * stored all the same: a negative index or one past the end wrote a heap
       * pointer (my_strcat) and a byte (dims0) outside those arrays, at an offset
       * the file chose -- the defect upstream's advisory PT-2026-146927 names in
       * rawtovcd.c, here in the reader the program itself uses. The same check
       * covers a plot read as "ac" whose header was not that of an AC analysis
       * (a plot whose whole name is `ac`): its table was sized for one column
       * per variable and written with four. Such a record refuses the file as a
       * record that cannot be read does (above).
       * Fenced by tests/headless/test_raw_variable_index.tcl. */
      if(i < 0 || i >= (ac_cols ? raw->nvars >> 2 : raw->nvars) || !raw->names) {
        dbg(0, "read_dataset(): WARNING (Variables): variable index %d out of range, "
               "malformed raw file, aborting, line:\n%s\n", i, line);
        extra_rawfile(3, NULL, NULL, -1.0, -1.0);
        exit_status = 0;
        goto read_dataset_done;
      }
      /* NAMES ARE STORED VERBATIM. There used to be a strtolower(varname) right
       * here, and deleting it is the whole of casemode item 1
       * (doc/claude/specs/raw_case_mode.md, doc/claude/casemode_batch/
       * DESIGN_REVISION.md sections 4 and 5).
       *
       * The fold was never about display: it made a query spelled in one case
       * resolve against a name stored in another. get_raw_index() transforms
       * the QUERY (verbatim -> UPPER -> lower -> v(...)), so with every stored
       * name lowercase both `v(en)` and `v(EN)` hit. That is what it bought,
       * and it cost the thing a case-capable simulator exists to deliver: under
       * ngspice `preserve` the file says `v(EN)` and the browser said `v(en)`,
       * and under `distinguish` `EN` and `en` are two real signals that folded
       * to one key -- XINSERT_NOREPLACE then silently dropped the second.
       *
       * The two other readers, vcd_read() and table_read(), already stored
       * verbatim, so this reader was the odd one out, not the rule. The query
       * side is where case-insensitivity belongs, and item 2 has now put it
       * there: get_raw_index() tries the exact spelling and then a case-folded
       * ALIAS INDEX over names[] (Raw.fold_table), suppressed when
       * raw->case_sensitive, and declining rather than guessing when two
       * different stored names fold to one key. So `v(en)` finds `v(EN)`
       * again, without any stored name being altered.
       *
       * ngspice::ngspice_data is NOT a set of folded keys either -- and this
       * paragraph used to say it was. Item 1 published every variable eagerly
       * under a folded key via an interim ngspice_data_key(); item 5b DELETED
       * both that helper and ngspice_data_publish(), and the array became a
       * lazy read-traced VIEW resolving through get_raw_index_in(), so there
       * are no stored keys to fold. See the block headed
       * "ngspice::ngspice_data IS A LAZY VIEW" further down this file and
       * doc/claude/specs/raw_case_mode.md section 13; DESIGN_REVISION.md
       * section 6's "keys stay folded" is superseded there. Corrected by
       * casemode item 15, which found this comment naming two functions that
       * no longer exist. */
      /* transform ':' hierarchy separators (Xyce) to '.' */
      ptr = varname;
      while(*ptr) {
        if(*ptr == ':') *ptr = '.';
        ++ptr;
      }
      if(ac_cols) { /* AC */
        /* THE `v(` PREFIX TEST IS CASE-INSENSITIVE, and it has to be now that the
         * fold above is gone. It used to be spelled `strstr(varname, "v(") ==
         * varname`, which only ever matched because strtolower() had just
         * guaranteed a lowercase prefix. Deleting the fold without touching it
         * changed the SHAPE of the derived names, not just their case: `V(Out)`
         * fell to the else-branch and derived `ph(V(Out))` instead of `ph(Out)`,
         * so a name that used to resolve returned -1 and item 2's folded-alias
         * rung could never repair it (folding `ph(V(Out))` yields `ph(v(out))`,
         * never `ph(out)`). Xyce -- the one simulator this batch believes writes
         * an uppercase `V(` -- is exactly the case it hit.
         * `varname` itself is NOT touched: the magnitude name keeps the file's
         * own spelling, only the prefix RECOGNITION is case-blind.
         * doc/claude/specs/raw_case_mode.md section 8. */
        int vpfx = (varname[0] == 'v' || varname[0] == 'V') && varname[1] == '(';
        my_strcat(_ALLOC_ID_, &raw->names[i << 2], varname);
        int_hash_lookup(&raw->table, raw->names[i << 2], (i << 2), XINSERT_NOREPLACE);
        if(vpfx /* || strstr(varname, "i(") == varname */) {
          my_mstrcat(_ALLOC_ID_, &raw->names[(i << 2) + 1], "ph(", varname + 2, NULL);
        } else {
          my_mstrcat(_ALLOC_ID_, &raw->names[(i << 2) + 1], "ph(", varname, ")", NULL);
        }
        int_hash_lookup(&raw->table, raw->names[(i << 2) + 1], (i << 2) + 1, XINSERT_NOREPLACE);

        if(vpfx /* || strstr(varname, "i(") == varname */) {
          my_mstrcat(_ALLOC_ID_, &raw->names[(i << 2) + 2], "re(", varname + 2, NULL);
        } else {
          my_mstrcat(_ALLOC_ID_, &raw->names[(i << 2) + 2], "re(", varname, ")", NULL);
        }
        int_hash_lookup(&raw->table, raw->names[(i << 2) + 2], (i << 2) + 2, XINSERT_NOREPLACE);

        if(vpfx /* || strstr(varname, "i(") == varname */) {
          my_mstrcat(_ALLOC_ID_, &raw->names[(i << 2) + 3], "im(", varname + 2, NULL);
        } else {
          my_mstrcat(_ALLOC_ID_, &raw->names[(i << 2) + 3], "im(", varname, ")", NULL);
        }
        int_hash_lookup(&raw->table, raw->names[(i << 2) + 3], (i << 2) + 3, XINSERT_NOREPLACE);
        /* 1244 (item A6-b): all four derived columns come from the one absent column */
        if(d0 && raw->dims0) {
          raw->dims0[i << 2] = 1;       raw->dims0[(i << 2) + 1] = 1;
          raw->dims0[(i << 2) + 2] = 1; raw->dims0[(i << 2) + 3] = 1;
        }

      } else {
        my_strcat(_ALLOC_ID_, &raw->names[i], varname);
        int_hash_lookup(&raw->table, raw->names[i], i, XINSERT_NOREPLACE);
        if(d0 && raw->dims0) raw->dims0[i] = 1;   /* 1244 (item A6-b) */
      }
      /* use hash table to store index number of variables */
      dbg(dbglev, "read_dataset(): get node list -> names[%d] = %s\n", i, raw->names[i]);
    }
    /* after this line comes the list of indexes and associated nodes */
    if(sim_type && !strncmp(line, "Variables:", 10)) {
      variables = 1 ;
    }
    if(sim_type) taken = 1; /* issue 1657: this pass has a plot of its own */
    my_free(_ALLOC_ID_, &line);
  } /*  while((line = my_fgets(fd, NULL))  */

  /* ISSUES 1657 AND 2146, THE SECOND PASS (the rules are above the `integrated
   * noise` arm). The caller asked for "op" or for "noise", the pass ran to
   * the end of the file, took no plot and held an Integrated Noise plot back:
   * the totals are this file's answer, as they always were. Run the pass
   * again from where it began, with that arm answering.
   *
   * WHAT THE FIRST PASS LEFT BEHIND, and why nothing read has to be thrown
   * away. A pass that took no plot never had `sim_type` set, and every write to
   * `raw` in the loop is behind `sim_type` -- the names, the values, npoints,
   * nvars, the hash table, datasets, raw->sim_type -- with this exception: a
   * casemode line standing before any `Plotname:` is the file's own and is
   * recorded while `sim_type` is still NULL. That field is put back to what it
   * was on entry, so the second pass meets the line as a first pass does. The
   * loop's own locals are put back to their initial values. `lowerline` is a
   * buffer the loop reuses; `line` is NULL here because my_fgets() answered
   * NULL, and `varname` is NULL because it is only allocated for a taken plot.
   * `type` still holds what the caller asked.
   *
   * A pass that stopped at a malformed header went to read_dataset_done and
   * never gets here; one that stopped at a malformed block had taken a plot.
   * If the stream cannot be put back the read ends as a read that found
   * nothing ends. */
  if(((op_asked && !integ_is_op) || (noise_asked && !integ_is_noise)) &&
     integ_held && !taken && !xfseek(fd, startpos, SEEK_SET)) {
    dbg(dbglev, "read_dataset(): no %s in the file: the integrated noise plot answers %s\n",
        op_asked ? "operating point" : "noise spectrum", op_asked ? "op" : "noise");
    integ_is_op = 1;
    integ_is_noise = 1;
    integ_held = 0;
    variables = 0;
    done_points = 0;
    n = 0;
    done_header = 0;
    ac = 0;
    d0 = 0;
    npoints = 0;
    nvars = 0;
    seen_plotname = 0;
    sim_type = NULL;
    totals_now = 0;
    raw->hdr_case_mode = hdr_case_mode_on_entry;
    goto read_dataset_pass;
  }

  /* issue 2146: a count that lies where it is used ends the read here: what
   * the read took is freed below, and no second pass is made */
  read_dataset_refused:
  /* no analysis was found: delete */
  if(exit_status != 1) {
    free_rawfile(rawptr, 0, no_warning);
  }
  read_dataset_done:
  if(line) my_free(_ALLOC_ID_, &line);
  if(lowerline) my_free(_ALLOC_ID_, &lowerline);
  if(varname) my_free(_ALLOC_ID_, &varname);
  if(exit_status == 1 && raw->datasets && raw->npoints) {
    dbg(dbglev, "raw file read: datasets=%d, last dataset points=%d, nvars=%d\n",
        raw->datasets,  raw->npoints[raw->datasets-1], raw->nvars);
  }
  return exit_status;
}

void free_rawfile(Raw **rawptr, int dr, int no_warning)
{
  int i;

  Raw *raw;
  if(!rawptr || !*rawptr) {
    if(!no_warning) {
      dbg(0, "free_rawfile(): no raw file to clear\n");
    }
    if(dr) draw();
    return;
  }
  raw = *rawptr;
  /* casemode item 5b: the lazy ngspice::ngspice_data view is PINNED to the
   * database that published it, so this is the one place that can leave it
   * holding a dangling Raw*. Disarm before anything is freed. */
  ngspice_data_forget(raw);
  if(!no_warning) {
    dbg(0, "free_rawfile(): clearing data\n");
  }
  if(raw->names) {
    for(i = 0 ; i < raw->nvars; ++i) {
      my_free(_ALLOC_ID_, &raw->names[i]);
    }
    my_free(_ALLOC_ID_, &raw->names);
  }
  /* NOT inside the `if(raw->names)` above: raw_deletevar() ends with
   * my_realloc(&raw->names, 0), which NULLs names[], so deleting the LAST
   * variable used to leak cursor_b_val (measured: valgrind, 32 bytes definitely
   * lost on a 4-variable raw whose every column is deleted). Pre-existing, not
   * introduced by the casemode work; fixed here because the same review that
   * measured it also measured that the alias index itself leaks nothing. */
  if(raw->cursor_b_val) my_free(_ALLOC_ID_, &raw->cursor_b_val);
  if(raw->dims0) my_free(_ALLOC_ID_, &raw->dims0);   /* 1244 (item A6-b) */
  if(raw->values) {
    /* free also extra column for custom data plots */
    for(i = 0 ; i <= raw->nvars; ++i) {
      my_free(_ALLOC_ID_, &raw->values[i]);
    }
    my_free(_ALLOC_ID_, &raw->values);
  }
  if(raw->sim_type) my_free(_ALLOC_ID_, &raw->sim_type);
  if(raw->req_sim_type) my_free(_ALLOC_ID_, &raw->req_sim_type);
  if(raw->npoints) my_free(_ALLOC_ID_, &raw->npoints);
  if(raw->rawfile) my_free(_ALLOC_ID_, &raw->rawfile);
  if(raw->schname) my_free(_ALLOC_ID_, &raw->schname);
  if(raw->table.table) int_hash_free(&raw->table);
  /* the case-folded alias index (casemode item 2); it is lazily built, so it is
   * usually NULL here, and int_hash_free() on a NULL table is a no-op anyway */
  if(raw->fold_table.table) int_hash_free(&raw->fold_table);
  my_free(_ALLOC_ID_, rawptr);

  if(has_x) {
    tclvareval("set tctx::", xctx->current_win_path, "_waves $simulate_bg", NULL);
    tclvareval("catch {", xctx->top_path, ".menubar entryconfigure Waves -background $simulate_bg}", NULL);
  }

  if(dr) draw();
}

/* caller must free returned pointer */
char *base64_from_file(const char *f, size_t *length)
{
  FILE *fd;
  struct stat st;
  unsigned char *s = NULL;
  char *b64s = NULL;
  size_t len;
  int stat_res;

  stat_res = stat(f, &st);
  if (stat_res == 0 && ( (st.st_mode & S_IFMT) == S_IFREG) ) {
    len = st.st_size;
    fd = my_fopen(f, fopen_read_mode);
    if(fd) {
      size_t bytes_read;
      s = my_malloc(_ALLOC_ID_, len);
      if((bytes_read = fread(s, 1, len, fd)) < len) {
        dbg(0, "base64_from_file(): less bytes FROM %S, got %ld bytes\n", f, bytes_read);
      }
      fclose(fd);
      b64s = base64_encode(s, len, length, 1);
      my_free(_ALLOC_ID_, &s);
    }
    else {
      dbg(0, "base64_from_file(): failed to open file %s for reading\n", f);
    }
  }
  return b64s;
}

/* "spice_data" attribute is set on instance by executing 'xschem embed_rawfile'
 * after seletcing the component */
int raw_read_from_attr(Raw **rawptr, const char *type, double sweep1, double sweep2)
{
  int res = 0;
  unsigned char *s;
  size_t decoded_length;
  FILE *fd;
  char *tmp_filename;
  Raw *raw;

  if(!rawptr) {
    dbg(0, "raw_read_from_attr(): NULL rawptr given\n");
    return res;
  }
  raw = *rawptr;
  if(raw) {
    dbg(0, "raw_read_from_attr(): must clear current raw file before loading new\n");
    return res;
  }
  if(xctx->lastsel==1 && xctx->sel_array[0].type==ELEMENT) {
    xInstance *i = &xctx->inst[xctx->sel_array[0].n];
    const char *b64_spice_data;
    size_t length;
    if(i->prop_ptr && (b64_spice_data = get_tok_value(i->prop_ptr, "spice_data", 0))[0]) {
      length = strlen(b64_spice_data);
      if( (fd = open_tmpfile("embedded_rawfile_", ".raw", &tmp_filename)) ) {
        s = base64_decode(b64_spice_data, length, &decoded_length);
        fwrite(s, decoded_length, 1, fd);
        fclose(fd);
        my_free(_ALLOC_ID_, &s);
        res = raw_read(tmp_filename, rawptr, type, 0, sweep1, sweep2);
        unlink(tmp_filename);
      } else {
        dbg(0, "raw_read_from_attr(): failed to open file %s for reading\n", tmp_filename);
      }
    }
  }
  return res;
}

/* casemode item 2: defined with get_raw_index()'s ladder, below; the three
 * places names[] moves have to drop the case-folded alias index */
static void raw_fold_table_clear(Raw *raw);

int raw_add_vector(const char *varname, const char *expr, int sweep_idx)
{
  int f;
  int res = 0;
  Raw *raw = xctx->raw;
  if(!raw || !raw->values) return 0;
  /* S9 HOOK D (decision D5, issue 0466). A raw MUTATED IN PLACE keeps the same
   * Raw allocation, the same level and the same annot_p, so the overlay epoch's
   * four raw terms all stand still while the numbers under them changed. rename
   * and set provably move nothing else; add/delete usually move nvars, so their
   * bumps are belt. Invariant I3: a vector that has gone away must render BLANK,
   * never the value it had a moment ago. The whole `raw` dispatcher arm was NOT
   * hooked instead -- `xschem raw value` is called by op_annot::text itself,
   * once per row per device, so that would self-invalidate every frame. */
  annot_data_changed();

  if(!int_hash_lookup(&raw->table, varname, 0, XLOOKUP)) {
    raw->nvars++;
    my_realloc(_ALLOC_ID_, &raw->names, raw->nvars * sizeof(char *));
    my_realloc(_ALLOC_ID_, &raw->cursor_b_val, raw->nvars * sizeof(double));
    raw->cursor_b_val[raw->nvars - 1] = 0.0;
    /* 1244 (item A6-b). Only when the array exists: a reader that never recorded the
     * field leaves it NULL, and my_realloc() on NULL would hand back UNINITIALISED
     * bytes, i.e. columns declared absent at random. A computed column is present. */
    if(raw->dims0) {
      my_realloc(_ALLOC_ID_, &raw->dims0, raw->nvars * sizeof(char));
      raw->dims0[raw->nvars - 1] = 0;
    }
    raw->names[raw->nvars - 1] = NULL;
    my_strdup2(_ALLOC_ID_, &raw->names[raw->nvars - 1], varname);
    int_hash_lookup(&raw->table, raw->names[raw->nvars - 1], raw->nvars - 1, XINSERT_NOREPLACE);
    my_realloc(_ALLOC_ID_, &raw->values, (raw->nvars + 1) * sizeof(SPICE_DATA *));
    raw->values[raw->nvars] = NULL;
    my_realloc(_ALLOC_ID_, &raw->values[raw->nvars], raw->allpoints * sizeof(SPICE_DATA));
    raw_fold_table_clear(raw); /* names[] grew: the alias index no longer covers it */
    res = 1;
  }
  /* Zero a freshly created column BEFORE evaluating anything into it, not only
   * when there is no expression -- issue 0325. The column a new vector gets is
   * the previous scratch column (see the my_realloc dance above): its contents
   * are whatever the last unnamed evaluation left there, or the uninitialised
   * heap my_realloc() handed read_raw_data_block(). plot_raw_custom_data()
   * returns -1 WITHOUT writing a single y[p] when it rejects the expression
   * (spec doc/claude/specs/calculator.md section 3.1: an unresolvable vector
   * name, or since issue 0325 a negative del() delay), so without this the
   * caller is handed a registered, plottable, Tcl-readable vector made of
   * uninitialised heap -- and wviewer::add_trace (src/wave_viewer.tcl:3785)
   * reaches exactly that path with an auto-generated NEW name. "The
   * destination column is not touched" is a safety property only if the
   * column has defined contents to begin with. */
  if(res == 1) {
    for(f = 0; f < raw->allpoints; f++) {
      raw->values[raw->nvars - 1][f] = 0.0;
    }
  }
  if(expr) {
    /* ISSUE 1650: ONE CALL PER DATASET, with that dataset's own extent.
     *
     * This used to be a single call over `0 .. allpoints - 1`, i.e. the whole
     * file as ONE sweep, while the graph door has always passed each dataset's
     * own `(ofs, ofs_end - 1)` -- the four `ofs` call sites in draw.c.  Every
     * STATEFUL opcode therefore carried its accumulator across the dataset
     * boundary, where the sweep variable jumps BACKWARDS (on
     * tests/headless/data/calc_fixture.raw, `time` is 0.009999999999999995 at
     * absolute point 100 and 0 at 101, a step of -0.01), so integ() added one
     * negative trapezoid at the seam, deriv() divided by a negative interval,
     * and prev()/del()/ravg() answered with the previous dataset's samples.
     * Measured through the Calculator's own door: `integ(v(sq))` on dataset 1
     * read 0.001800000000000001 against a true 0.0033999999999999989, and
     * `sqrt(integ(v(div)^2))` was REFUSED as "not a finite number (-nan)"
     * because the seam drove the accumulator negative.  The user is already on
     * this path: calc::fn_argspec offers a `dataset` field on the shipped
     * riseTime and dutyCycle.
     *
     * ⚠ THIS LOOP ALONE IS A REGRESSION, which is why part 2 exists --
     * plot_raw_custom_data()'s token scan widens `first` BACKWARDS, is
     * dataset-blind, and the point loop writes at every `p` from there.  See
     * the clamp comment in plot_raw_custom_data().  Both halves land together
     * or dataset 0's correct answers are destroyed.
     *
     * `break` on a negative return, so a rejected expression (an unresolvable
     * vector name, or issue 0325's negative del() delay) stops where HEAD's
     * single call stopped and leaves the rest of the column as it was.
     *
     * ⚠ AND A MULTI-DATASET OPERATING POINT RAW HAS TO BE COALESCED FIRST.
     * A parametric .op writes ONE single-point dataset per parameter value, so
     * per-dataset evaluation makes `first == last` in every dataset, and
     * without this transform the pseudo-sweep trapezoid `v(out) integ()` owes
     * a 4-point multi-OP raw is lost.  Band DS10 asserts the correct series
     * against a reference derived from the fixture, so no figure is quoted
     * here.  The product's intent is settled: graph_x_extent(),
     * graph_fullyzoom() and draw_graph() in src/draw.c all flatten such a
     * database into one sweep for the duration of the call.
     * The same transform sat inside an `#if 0` block -- whose own comment read
     * "seems not necessary..." -- in
     * scheduler.c's `raw add` arm, where it genuinely was unnecessary while
     * this function passed `first = 0, last = allpoints - 1` -- that already
     * flattened the file.  The loop above is what makes it necessary, so it
     * moved here, next to the loop it protects.
     *
     * ⚠ WITHOUT the `sch_waves_loaded() != -1` term the dead block carried.
     * TWO of the three live sites do not ask for it -- graph_x_extent() guards
     * only on !raw/!values/!npoints, and draw_graph()'s apply is unguarded
     * (its restore is guarded, which is why the restore here is unconditional,
     * below).  graph_fullyzoom() DOES: its whole body sits inside
     * `if(sch_waves_loaded() >= 0)`.  Requiring it here would therefore
     * make `xschem raw add` DISAGREE with two of the three on a raw that is
     * merely read rather than attached to the current schematic -- the opposite
     * of this fix's purpose.  The restore is unconditional for the same reason:
     * in draw_graph() the apply is unguarded while the restore is guarded by
     * sch_waves_loaded(), so a database whose attachment changed mid-call would
     * keep the clobbered dataset table.  Not this function's bug to fix, but
     * not one to copy either.
     *
     * Fenced by band DS of tests/headless/test_divis_zero_1628.tcl: DS1/DS6
     * the three-way discrimination, DS9 the evaluated windows, DS10 the
     * multi-OP raw. */
    int d, ofs = 0;
    int save_datasets = -1, save_npoints = -1;
    if(raw->sim_type && !strcmp(raw->sim_type, "op") &&
       raw->datasets > 1 && raw->npoints && raw->npoints[0] == 1) {
      save_datasets = raw->datasets;
      raw->datasets = 1;
      save_npoints = raw->npoints[0];
      raw->npoints[0] = raw->allpoints;
    }
    if(raw->datasets > 0 && raw->npoints) {
      for(d = 0; d < raw->datasets; d++) {
        int np = raw->npoints[d];
        if(np <= 0) continue;
        if(ofs >= raw->allpoints) break;
        if(ofs + np > raw->allpoints) np = raw->allpoints - ofs;
        if(plot_raw_custom_data(sweep_idx, ofs, ofs + np - 1, expr, varname) < 0) break;
        ofs += np;
      }
    } else {
      plot_raw_custom_data(sweep_idx, 0, raw->allpoints -1, expr, varname);
    }
    if(save_npoints != -1) { /* restore multiple OP points */
      raw->datasets = save_datasets;
      raw->npoints[0] = save_npoints;
    }
  }
  return res;
}

/* read a ngspice raw file (with data portion in binary format) */
int raw_read(const char *f, Raw **rawptr, const char *type, int no_warning, double sweep1, double sweep2)
{
  int res = 0;
  FILE *fd;
  Raw *raw;

  if(!rawptr) {
    dbg(0, "NULL rawptr pointer given\n");
    return res;
  }
  if(*rawptr) {
    dbg(0, "raw_read(): must clear current raw file before loading new\n");
    return res;
  }
  dbg(1, "raw_read(): type=%s\n", type ? type : "<NULL>");
  fd = my_fopen(f, fopen_read_mode);
  if(fd) {
    *rawptr = my_calloc(_ALLOC_ID_, 1, sizeof(Raw));
    raw = *rawptr;
    raw->level = -1;
    raw->annot_p = -1;
    raw->sweep1 = sweep1;
    raw->sweep2 = sweep2;
    raw->annot_sweep_idx = -1;
    int_hash_init(&raw->table, HASHSIZE);
    if((res = read_dataset(fd, rawptr, type, no_warning)) == 1) {
      int i;
      set_modify(-2); /* clear text floater caches */
      my_strdup2(_ALLOC_ID_, &raw->rawfile, f);
      my_strdup2(_ALLOC_ID_, &raw->schname, xctx->sch[xctx->currsch]);
      raw->level = xctx->currsch;
      /* PRIME SOURCE 3 while its own schematic is still the current one. The
       * comparison is read-only (no prepare_netlist_structs, no side effects)
       * and this is the one moment it is guaranteed answerable, so the verdict
       * survives a descend -- see Raw.sch_case_mode. Off any hot path: one walk
       * per raw READ, against 147 ms per call if a Ctrl-K asked for it instead
       * (item 3 receipt section 5). */
      raw_case_mode_schematic(raw);
      raw->allpoints = 0;
      for(i = 0; i < raw->datasets; ++i) {
        raw->allpoints +=  raw->npoints[i];
      }
      dbg(0, "Raw file data read: %s\n", f);
      dbg(0, "points=%d, vars=%d, datasets=%d sim_type=%s\n",
             raw->allpoints, raw->nvars, raw->datasets, raw->sim_type ? raw->sim_type : "<NULL>");

      /* ISSUES 0865 / 0868 -- GUARD G1: LOADING A WAVEFORM FILE IS NOT A REQUEST.
       *
       * This was the first of two UNGATED publishers, and it is the one the 0865
       * transcript opens with. With `Simulation > Graphs > Live annotate probes
       * with 'b' cursor` UNTICKED -- its shipped state -- a sheet carrying a
       * graph rect with cursor B on ACQUIRED a node-voltage annotation the
       * moment a raw was read, before the user pressed anything. Move the cursor
       * afterwards and the painted number does not follow: RULING D5-1, a number
       * that was not measured for the state it is shown in. The user's words on
       * the family: "MUST ONLY HAPPEN WHEN USER REQUESTS IT!!".
       *
       * It also drove a straight RULING 0856 breach. update_op() below already
       * refuses to publish a transient's point 0 as an operating point, so the
       * `6` chord paints nothing on a pure transient -- while this site put a
       * transient node voltage on that same surface unasked. 0856 closed one
       * road and left this one open; this closes it.
       *
       * The spelling matches the six cursor-motion sites (callback.c x5,
       * scheduler.c swap_cursors) exactly, so one grep finds one gate shape.
       * ⚠ Both arms of `xschem set cursor2_x` are deliberately NOT gated -- a
       * typed verb naming a time IS a request. doc/claude/issues/0868-*.md;
       * pinned by row V25 of tests/headless/test_op_annot.tcl. Rows V22 (both
       * legs) and V24 are this guard's measurement. */
      if(tclgetboolvar("live_cursor2_backannotate") && (xctx->graph_flags & 4)) {
        /* cursor2 enabled in first graph, AND the user asked to follow it */
        if(xctx->rects[GRIDLAYER] > 0)  {
          xRect *r;
          r = &xctx->rect[GRIDLAYER][0];
          if(r->flags & 1) {
            /* don't overwrite xctx->graph_struct, being used in draw_graph() which calls raw_read() */
            Graph_ctx gr_ctx;
            setup_graph_data(0, 0, &gr_ctx);
            backannotate_at_cursor_b_pos(r, &gr_ctx);
          }
        }
      }
    } else {
      /* free_rawfile(rawptr, 0, 0); */ /* do not free: already done in read_dataset()->extra_rawfile() */
      if(!no_warning) {
        dbg(0, "raw_read(): no useful data found\n");
      }
    }
    fclose(fd);
    if(has_x) {
      if(sch_waves_loaded() >= 0) {
        tclvareval("set tctx::", xctx->current_win_path, "_waves Green", NULL);
        tclvareval("catch {", xctx->top_path, ".menubar entryconfigure Waves -background Green}", NULL);
      } else {
        tclvareval("set tctx::", xctx->current_win_path, "_waves $simulate_bg", NULL);
        tclvareval("catch {", xctx->top_path, ".menubar entryconfigure Waves -background $simulate_bg}", NULL);
      }
    }
    return res;
  }
  if(!no_warning) {
    dbg(0, "raw_read(): failed to open file %s for reading\n", f);
  }
  return 0;
}

int raw_renamevar(const char *old_name, const char *new_name)
{
  int n, ret = 0;
  Raw *raw = xctx->raw;
  Int_hashentry *entry;

  n = get_raw_index(old_name, &entry);
  if(n < 0) return ret;
  /* S9 HOOK D (decision D5, issue 0466). A raw MUTATED IN PLACE keeps the same
   * Raw allocation, the same level and the same annot_p, so the overlay epoch's
   * four raw terms all stand still while the numbers under them changed. rename
   * and set provably move nothing else; add/delete usually move nvars, so their
   * bumps are belt. Invariant I3: a vector that has gone away must render BLANK,
   * never the value it had a moment ago. The whole `raw` dispatcher arm was NOT
   * hooked instead -- `xschem raw value` is called by op_annot::text itself,
   * once per row per device, so that would self-invalidate every frame. */
  annot_data_changed();
  dbg(1, "n=%d, %s \n", n, entry->token);
  int_hash_lookup(&raw->table, entry->token, 0, XDELETE);
  my_strdup2(_ALLOC_ID_, &raw->names[n], new_name);
  int_hash_lookup(&raw->table, raw->names[n], n, XINSERT); /* update hash table */
  raw_fold_table_clear(raw); /* names[n] changed spelling */
  ret = 1;
  return ret;
}

int raw_deletevar(const char *name)
{
  int ret = 0;
  int i, n;
  Raw *raw = xctx->raw;
  Int_hashentry *entry;

  n = get_raw_index(name, &entry);
  if(n < 0) return ret;
  /* S9 HOOK D (decision D5, issue 0466). A raw MUTATED IN PLACE keeps the same
   * Raw allocation, the same level and the same annot_p, so the overlay epoch's
   * four raw terms all stand still while the numbers under them changed. rename
   * and set provably move nothing else; add/delete usually move nvars, so their
   * bumps are belt. Invariant I3: a vector that has gone away must render BLANK,
   * never the value it had a moment ago. The whole `raw` dispatcher arm was NOT
   * hooked instead -- `xschem raw value` is called by op_annot::text itself,
   * once per row per device, so that would self-invalidate every frame. */
  annot_data_changed();
  dbg(1, "n=%d, %s \n", n, entry->token);
  int_hash_lookup(&raw->table, entry->token, 0, XDELETE);
  my_free(_ALLOC_ID_, &raw->names[n]);
  for(i = n + 1; i < raw->nvars; i++) {
    int_hash_lookup(&raw->table, raw->names[i], i - 1, XINSERT); /* update hash table */
    raw->names[i - 1] = raw->names[i];
  }
  my_free(_ALLOC_ID_, &raw->values[n]);
  for(i = n + 1; i <= raw->nvars; i++) {
    raw->values[i - 1] = raw->values[i];
  }
  /* 1244 (item A6-b) -- the absence byte follows its column, like names[] and
   * values[] above. The array is left at its old length: over-allocated by one
   * is harmless, and raw_vector_absent() bounds every read on nvars.
   * raw->cursor_b_val, the array this one qualifies, is NOT shifted here --
   * pre-existing, measured while writing this loop, filed as issue 1262. */
  if(raw->dims0) {
    for(i = n + 1; i < raw->nvars; i++) raw->dims0[i - 1] = raw->dims0[i];
  }
  raw->nvars--;
  my_realloc(_ALLOC_ID_, &raw->names, sizeof(char *) * raw->nvars);
  /* (nvars + 1), NOT nvars + 1 byte: `values` carries nvars+1 columns, the last
   * being the scratch column custom-wave expressions are evaluated into
   * (landmine 1). The old precedence bug shrank the array to 8*nvars+1 bytes,
   * truncating that slot away; the next `raw add` grew it back and wrote into
   * what was uninitialised memory -- valgrind: "Invalid write of size 8" in
   * plot_raw_custom_data <- raw_add_vector, then SIGSEGV. It survived under
   * plain glibc only because the shrinking realloc happened to stay in place.
   * Pre-existing (upstream 7a45497b) and backlog item 3 of
   * doc/claude/code_analysis/waveform_subsystem_reference.md; fixed here
   * because tests/headless/test_wave_markers.tcl is the tree's first caller of
   * `xschem raw del`. */
  my_realloc(_ALLOC_ID_, &raw->values, sizeof(SPICE_DATA *) * (raw->nvars + 1));
  /* EVERY name after n moved down one column, so a surviving alias index would
   * resolve a fuzzy query to the wrong column -- silently wrong data, not a
   * miss. Dropping it is the only correct answer. */
  raw_fold_table_clear(raw);
  ret = 1;
  return ret;
}

/* R110d needs it here and it is defined next to extra_rawfile(), a few hundred
 * lines below. Forward-declared rather than moved, the way raw_fold_table_clear()
 * already is above: the re-stamp belongs beside the arm it was written for. */
static void raw_restamp_design(void);

/* create a new raw file with '(max - min) / step' points with only a sweep variable in it. */
int new_rawfile(const char *name, const char *type, const char *sweepvar,
                       double start, double end, double step)
{
  int i;
  int ret = 1;
  Raw *raw;
  int number = (int)floor((end - start) / step) + 1;

  /* allocate xctx->extra_raw_arr array */
  if(xctx->extra_raw_n >= xctx->extra_raw_size) {
    int old_size = xctx->extra_raw_size;
    xctx->extra_raw_size += 20; 
    my_realloc(_ALLOC_ID_, &xctx->extra_raw_arr, sizeof(Raw *) * xctx->extra_raw_size);
    memset(xctx->extra_raw_arr + old_size, 0, sizeof(Raw *) * (xctx->extra_raw_size - old_size));
  }

  /* if not already done insert base raw file (if there is one) into xctx->extra_raw_arr[0] */
  if(xctx->raw && xctx->extra_raw_n == 0) {
    xctx->extra_raw_arr[xctx->extra_raw_n] = xctx->raw;
    xctx->extra_raw_n++;
  }

  if(xctx->extra_raw_n < xctx->extra_raw_size  && name && type) {
    for(i = 0; i < xctx->extra_raw_n; i++) {
      /* the sixth and last registry lookup loop, guarded like the five in
       * extra_rawfile() (issue 0306): this one reaches a NULL rawfile through
       * the same door -- the adopt block a dozen lines above takes whatever
       * xctx->raw points at into slot 0, orphan included -- and survived only
       * because its sim_type test short-circuits first, which is luck, not a
       * guard on the thing it reads */
      if(xctx->extra_raw_arr[i]->sim_type && xctx->extra_raw_arr[i]->rawfile &&
         !strcmp(xctx->extra_raw_arr[i]->rawfile, name) &&
         !strcmp(xctx->extra_raw_arr[i]->sim_type, type)
        ) break;
    }

    if(i >= xctx->extra_raw_n) { /* file not already loaded: create it and switch to it */
      double t;

      xctx->raw = my_calloc(_ALLOC_ID_, 1, sizeof(Raw));
      raw = xctx->raw;
      raw->level = -1;
      raw->sweep1 = -1.0;
      raw->sweep2 = -1.0;
      raw->annot_p = -1;
      raw->annot_sweep_idx = -1;

      int_hash_init(&raw->table, HASHSIZE);
      my_strdup2(_ALLOC_ID_, &raw->rawfile, name);
      my_strdup2(_ALLOC_ID_, &raw->schname, xctx->sch[xctx->currsch]);
      my_strdup(_ALLOC_ID_, &raw->sim_type, type);
      raw->level = xctx->currsch;
      my_realloc(_ALLOC_ID_, &raw->npoints, 1 * sizeof(int)); /* for now assume only one dataset */
      raw->datasets = 1;
      raw->allpoints = number;
      raw->npoints[0] = number;
      raw->nvars = 1;
      raw->values = my_calloc(_ALLOC_ID_, raw->nvars + 1, sizeof(SPICE_DATA *));
      raw->values[0] = my_calloc(_ALLOC_ID_, number,  sizeof(SPICE_DATA));
      raw->values[1] = my_calloc(_ALLOC_ID_, number,  sizeof(SPICE_DATA));
      raw->names = my_calloc(_ALLOC_ID_, raw->nvars, sizeof(char *));
      raw->cursor_b_val = my_calloc(_ALLOC_ID_, raw->nvars, sizeof(double));
      my_strdup2(_ALLOC_ID_, &raw->names[0], sweepvar);
      int_hash_lookup(&raw->table, raw->names[0], 0, XINSERT_NOREPLACE);

      for(i = 0; i < number; i++) {
        t = start + i * step;
        raw->values[0][i] = t;
      }

      xctx->extra_raw_arr[xctx->extra_raw_n] = xctx->raw;
      xctx->extra_prev_idx = xctx->extra_idx;
      xctx->extra_idx = xctx->extra_raw_n;
      xctx->extra_raw_n++;
    } else { /* file found: switch to it */
      dbg(1, "new_rawfile() %d read: found: switch to it\n", i);
      xctx->extra_prev_idx = xctx->extra_idx;
      xctx->extra_idx = i;
      xctx->raw = xctx->extra_raw_arr[xctx->extra_idx];
      /* R110d -- doc/claude/specs/results_selection.md section 3.1, the THIRD
       * verbatim copy of the "file found: switch to it" branch, measured by
       * results batch item 3 (0509 closed naming it, with no reproducer built
       * either way). It IS reachable with a stale stamp, and this is the
       * measurement, on the shipped verb and the pristine binary:
       *
       *   load cellA ; xschem raw new hist.raw distrib vsweep 0 1.0 0.1
       *     -> rc=1  loaded=0  index vsweep=0
       *   load cellB (unrelated)      -> loaded=-1 index=-1   (F4, by design)
       *   xschem raw new hist.raw ... -> rc=0  loaded=-1 index=-1
       *
       * i.e. "build me this dataset, here" found the name already taken,
       * made it current, and left it bound to cellA -- so the `xschem raw
       * add` / `xschem raw set` calls that always follow write into a database
       * no lookup in this design can see. That is 0509's symptom with a
       * different verb.
       *
       * WHO REACHES IT -- CORRECTED BY THE FIXER ROUND. An earlier version of
       * this note said the SHIPPED launcher reaches it, because the dataset
       * name in xschem_library/ngspice/autozero_comp.sch is the constant
       * `distrib`. IT DOES NOT, and the measurement says why: that launcher's
       * FIRST line is `xschem raw_read ...`, which CLEARS THE WHOLE REGISTRY
       * (extra_rawfile(3, ...), src/scheduler.c) and takes the previous design's
       * `distrib` dataset with it, so the `xschem raw new distrib` further down
       * always CREATES (rc 1) and never finds. Measured on the item binary:
       * cellA raw_read -> raw new distrib -> rc 1, slots {an.raw tran} {distrib
       * distrib}; load cellB, raw_read -> slots {an.raw tran} only, distrib
       * gone; raw new distrib -> rc 1 again. What DOES reach the branch is a
       * Tcl author calling `xschem raw new <same name>` a second time without
       * an intervening clear -- a documented verb (doc/xschem_man/
       * developer_info.html) typed twice, which is the sequence group W of
       * tests/headless/test_results_select.tcl drives.
       *
       * UNCONDITIONAL here, unlike the two extra_rawfile() arms, and that is
       * not an inconsistency: RAW_READ_REBIND exists because src/draw.c reaches
       * those arms while merely painting a graph rect (R110c/U10). new_rawfile()
       * has exactly ONE caller in the tree -- the `xschem raw new` verb,
       * src/scheduler.c -- and a Tcl verb is a user gesture by definition.
       * `grep -rn new_rawfile src/` is the whole audience.
       * The return value is NOT changed: 0 still means "already loaded". */
      raw_restamp_design();
      ret = 0;
    }
  } else {
    ret = 0;
  }
  return ret;
}

/* ===========================================================================
 * THE READER DISPATCH — one table, one function, no second copy (issue 0290)
 *
 * A database's `type` token is not a label pinned on after the fact: it is the
 * KEY that chooses which parser reads the file. "vcd" means vcd_read(), "table"
 * means table_read(), anything else means the ngspice raw parser raw_read().
 * Hand a "table" to raw_read() and read_dataset() looks for `Plotname:` /
 * `No. Variables:` / `Values:`, finds none, and returns 0 — no crash, no dialog,
 * just no data.
 *
 * This used to be an `else if` chain written out once in extra_rawfile() and a
 * second, SHORTER time in the `xschem raw_read` arm of scheduler.c. The two
 * drifted: the scheduler copy knew "vcd" and not "table", so
 * `xschem raw_read <f> table` — which open_sub_schematic() and hi_descend()
 * generate verbatim when they carry the current database into a new window,
 * `xschem raw_read $rawfile [xschem raw_query sim_type]` — fed a table file to
 * the spice parser after the arm had already cleared the whole registry. That
 * is issue 0290. Adding a third parallel chain would only queue up the next
 * drift, so the dispatch now lives HERE, exactly once, driven by the table
 * below; adding a reader means adding one row and nothing else.
 *
 * raw_type_is_non_spice() exists so callers that need to know WHICH registry
 * protocol applies (extra_rawfile() dedups non-spice databases on filename
 * alone, spice ones on filename+sim_type) ask the same table that picks the
 * reader, instead of re-listing the type tokens.
 * ===========================================================================
 */
static struct raw_reader_entry {
  const char *type;
  int (*read)(const char *f);   /* builds xctx->raw; 1 on success */
  int digital;                  /* 1 = logic levels over time, NOT volts (spec D5) */
} raw_reader_table[] = {
  {"table", table_read, 0},
  {"vcd",   vcd_read,   1}
};
#define N_RAW_READERS ((int)(sizeof(raw_reader_table) / sizeof(raw_reader_table[0])))

/* 1 if `type` selects one of the non-spice readers above, 0 for a spice raw
 * (and for a NULL/empty type, which means "first analysis found in the file") */
int raw_type_is_non_spice(const char *type)
{
  int i;
  if(!type || !type[0]) return 0;
  for(i = 0; i < N_RAW_READERS; i++) {
    if(!strcmp(type, raw_reader_table[i].type)) return 1;
  }
  return 0;
}

/* ===========================================================================
 * SPEC D5 -- WHAT A DIGITAL DATABASE CONTRIBUTES TO BACKANNOTATION: NOTHING.
 * doc/claude/specs/mixed_signal_signal_browser.md, row D5 and the section
 * "D5 -- backannotation and the digital database".
 *
 * RULING D5-1: a digital database contributes NOTHING to annotate_op() and
 * NOTHING to the schematic voltage overlay. Backannotation puts OPERATING
 * POINT values on the schematic -- node voltages and device currents. A VCD
 * carries logic levels over time. A logic level is not a voltage: `1` is not
 * 1.8 V, it is `1`, and vcd_read() additionally encodes X as 0.5 and Z as 0.3
 * (VCD_VX / VCD_VZ, src/vcd_read.c DECISION 3), so publishing them would put
 * "0.5 V" on a net whose value is UNKNOWN and "0.3 V" on one that is floating,
 * neither of which is a measurement. Every one of those numbers is
 * fabricated, and a fabricated number on a schematic is indistinguishable
 * from a measured one.
 *
 * RULING D5-2: the exclusion is SINGLE-SOURCED, right here, off the same
 * table that picks the reader. A future database type answers the question by
 * filling in the `digital` column of its own row, and inherits every
 * enforcement point below rather than re-deriving the decision at each one.
 * Never `!strcmp(sim_type, "vcd")` at a backannotation site.
 * ===========================================================================
 */

/* 1 if `type` names a database of logic levels rather than analog values.
 * A NULL/empty type is a spice raw ("first analysis found in the file"). */
int raw_type_is_digital(const char *type)
{
  int i;
  if(!type || !type[0]) return 0;
  for(i = 0; i < N_RAW_READERS; i++) {
    if(!strcmp(type, raw_reader_table[i].type)) return raw_reader_table[i].digital;
  }
  return 0;
}

/* the same question asked of a loaded database. A NULL Raw is not digital:
 * "nothing is loaded" is not "a digital thing is loaded". */
int raw_is_digital(const Raw *raw)
{
  if(!raw) return 0;
  return raw_type_is_digital(raw->sim_type);
}

/* RULING D5-4 -- ONE SENTENCE, MINTED ONCE, RENDERED BY THE CALLERS.
 * Item 5's rule for the empty-pane notice (doc/claude/specs/…, RULING F1e/F1f)
 * applied to the engine side: the refusal is where the reason is known, so the
 * sentence is minted here and every caller renders it rather than composing a
 * second, drifting one. Says WHAT was refused, WHY, and names the database.
 *
 * Emits it on the CIW when there is a GUI (the guarded ciw_echo idiom,
 * [[ciw-feedback-channels]]) and on the debug channel always, then RETURNS it
 * so a caller with a Tcl result to set can hand the same words to the script
 * that asked. Never called from the cursor-motion path -- see D5-3. */
const char *backannot_refuse_digital(const char *dbname)
{
  static char msg[512];
  const char *n = (dbname && dbname[0]) ? dbname : "that results database";
  my_snprintf(msg, S(msg),
    "backannotation: '%s' is a digital results database -- it carries logic "
    "levels over time, not an operating point, so there are no voltages or "
    "currents in it to annotate onto the schematic", n);
  dbg(0, "%s\n", msg);
  if(has_x) {
    /* ⚠ `dbname` IS A USER-SUPPLIED PATH -- it arrives from `xschem annotate_op
     * <file>`, i.e. from whatever the user picked in select_raw's file dialog
     * (which offers an `All Files *` filter). It must therefore NEVER be
     * spliced into a Tcl script by concatenation: the obvious
     *   tclvareval("... {ciw_echo {", msg, "} note}", NULL)
     * puts the path inside a brace group, so a path containing `}` closes the
     * group early -- at best the notice is lost to `extra characters after
     * close-brace` and the user is told nothing, at worst the remainder of the
     * path is EXECUTED as Tcl in the GUI session (measured: a path spelled
     *   /tmp/p} note}; set ::PWNED 1; if {1} {list a.vcd
     * set ::PWNED). The sentence is handed over as a VARIABLE instead, which no
     * path content can escape from. Every other tclvareval() ciw_echo site in
     * the tree interpolates program-generated text; this is the first to
     * interpolate a path, so the quoting discipline starts here. */
    tclsetvar("__backannot_refuse_msg", msg);
    tcleval("if {[info procs ciw_echo] ne {}} {ciw_echo $::__backannot_refuse_msg note}");
    Tcl_UnsetVar(interp, "__backannot_refuse_msg", TCL_GLOBAL_ONLY);
  }
  return msg;
}

/* ISSUE 0836 -- THE SAME SENTENCE SHAPE FOR THE OTHER "PUBLISHES NOTHING" CASE.
 * A results database with no simulation points in it carries no operating
 * point either, and unguarded it does not merely publish nothing -- it
 * SIGSEGVs (see the guard in update_op() for the mechanism).
 *
 * WHY THIS IS THE ORDINARY PATH AND NOT A CORNER: ngspice writes
 * `No. Points: 0` into the raw header when a run STARTS and backfills the real
 * count only when it ENDS. So for the entire duration of every simulation the
 * file on disk is a well-formed, UNTRUNCATED, zero-point raw. Measured
 * 2026-08-26 against a real 868 KB mid-run /usr/local/bin/ngspice-46+ transient
 * raw: read_dataset() reports it a success with points=0, no truncation logic
 * is involved at all, and there is no `binary block is not of correct size`
 * warning to notice. Pressing Annotate Operating Point while a simulation runs
 * is therefore this sentence's routine, intended audience.
 *
 * Minted here rather than at the caller for the same reason D5-4 gives: the
 * refusal is where the reason is known. Same anti-splice discipline as
 * backannot_refuse_digital() above -- `dbname` is a user-supplied path and is
 * handed to Tcl as a VARIABLE, never concatenated into a script. */
const char *backannot_refuse_empty(const char *dbname)
{
  static char msg[512];
  const char *n = (dbname && dbname[0]) ? dbname : "that results database";
  my_snprintf(msg, S(msg),
    "backannotation: '%s' holds no simulation points yet -- a spice raw file "
    "reports 'No. Points: 0' from the moment its run starts until the moment it "
    "ends, so while the simulation is still running there is nothing in it to "
    "annotate onto the schematic", n);
  dbg(0, "%s\n", msg);
  if(has_x) {
    tclsetvar("__backannot_refuse_msg", msg);
    tcleval("if {[info procs ciw_echo] ne {}} {ciw_echo $::__backannot_refuse_msg note}");
    Tcl_UnsetVar(interp, "__backannot_refuse_msg", TCL_GLOBAL_ONLY);
  }
  return msg;
}

/* RULING D5-6 -- THE TYPE TOKEN IS NOT THE ONLY WAY TO ASK FOR A DIGITAL
 * DATABASE, so it cannot be the only thing the refusal keys on.
 *
 * `xschem annotate_op <file>` takes the type as an OPTIONAL 4th argument, and
 * BOTH shipped GUI call sites (src/xschem.tcl, the Op Annotate menu entries)
 * pass a filename ALONE -- select_raw's dialog offers an `All Files *` filter,
 * so pointing Op Annotate at a .vcd is a thing a user can do in two clicks. A
 * refusal that only fires on `annotate_op <f> <lvl> vcd` never fires for them:
 * the op/dc/tran fallbacks each fail on a VCD, and the user is left with the
 * silently empty schematic (plus a wiped annotation array) that D5-3's
 * before-any-side-effect placement exists to prevent.
 *
 * So the file is asked what it is. The answer is definitive rather than a
 * guess: `$enddefinitions` is MANDATORY in every VCD (IEEE 1364 section 18.2 --
 * vcd_read() itself will not accept a file without it) and appears in no spice
 * rawfile, ascii or binary. The extension is deliberately NOT consulted: a
 * VCD named .raw is still a VCD, and a spice raw named .vcd is still a raw, and
 * only the content knows which. Sniffs the head of the file only, so the cost
 * is one fopen + one fread on a path the user just asked to load anyway.
 *
 * Returns 0 for a file that cannot be opened: "unreadable" is not "digital",
 * and the load below will report the real error. */
int raw_file_is_digital(const char *f)
{
  FILE *fd;
  char buf[4097];
  size_t n;
  int found = 0;
  if(!f || !f[0]) return 0;
  fd = my_fopen(f, fopen_read_mode);
  if(!fd) return 0;
  n = fread(buf, 1, sizeof(buf) - 1, fd);
  fclose(fd);
  buf[n] = '\0';
  /* strstr is safe on the NUL-terminated head even for a binary raw: it simply
   * stops at the first NUL, and a spice binary raw's ASCII header never carries
   * a VCD keyword. */
  if(strstr(buf, "$enddefinitions")) found = 1;
  if(found) dbg(1, "raw_file_is_digital(): %s sniffs as a VCD ($enddefinitions)\n", f);
  return found;
}

/* Read `f` with the reader that `type` selects. Every caller that turns a
 * (file, type) pair into a loaded database must come through here.
 *
 * The non-spice readers build xctx->raw directly (they take no rawptr), so a
 * foreign destination is refused rather than silently ignored.
 *
 * They also do not all stamp sim_type: vcd_read() does, table_read() does not.
 * Stamping it here for every one of them is not cosmetic — a database whose
 * sim_type is NULL is a live hazard. Seven sites strcmp() it with no NULL guard
 * (scheduler.c: the `raw switch` and `raw switch_back` update_op() gates and the
 * annotate_op arm; callback.c backannotate_at_cursor_b_pos(); draw.c
 * graph_fullyzoom(), calc_custom_data_yrange() and draw_graph()),
 * `xschem raw_query sim_type` hands the bare
 * pointer to Tcl_SetResult(), and both lookup loops in extra_rawfile() skip an
 * entry with a NULL sim_type — so such a database can never be reached by
 * `xschem raw switch` again. */
int read_rawfile_by_type(const char *f, Raw **rawptr, const char *type,
                         int no_warning, double sweep1, double sweep2)
{
  int i;
  if(type && !type[0]) type = NULL; /* empty type == unspecified, as extra_rawfile() has it */
  for(i = 0; i < N_RAW_READERS; i++) {
    if(type && !strcmp(type, raw_reader_table[i].type)) {
      int res;
      if(rawptr != &xctx->raw) {
        dbg(0, "read_rawfile_by_type(): the %s reader builds xctx->raw, "
               "refusing a different destination\n", type);
        return 0;
      }
      res = raw_reader_table[i].read(f);
      if(res && xctx->raw) my_strdup(_ALLOC_ID_, &xctx->raw->sim_type, type);
      return res;
    }
  }
  return raw_read(f, rawptr, type, no_warning, sweep1, sweep2);
}

/* Repaint the Waves menubar cue from whatever xctx->raw points at RIGHT NOW.
 *
 * free_rawfile() paints the cue grey unconditionally, and it is called on paths
 * that then put a perfectly good database back: extra_rawfile()'s two
 * restore-on-failure branches (`xctx->raw = save`) are the ones that matter --
 * a failed read there disposes of its own half-built Raw (raw_read() and
 * vcd_read() always did, table_read() now does too, issue 0306) and the grey
 * that free_rawfile() left behind outlives the restore. The user is then
 * looking at plotted waveforms under a menu that says there are none.
 * raw_read() already re-asks sch_waves_loaded() for exactly this reason, but it
 * asks BEFORE the restore, so its answer is about the failed read, not about
 * what the caller ends up with. Asking again after the restore is the only
 * place the question has the right answer. No-op without X. */
static void update_waves_menu_cue(void)
{
  if(!has_x) return;
  if(sch_waves_loaded() >= 0) {
    tclvareval("set tctx::", xctx->current_win_path, "_waves Green", NULL);
    tclvareval("catch {", xctx->top_path, ".menubar entryconfigure Waves -background Green}", NULL);
  } else {
    tclvareval("set tctx::", xctx->current_win_path, "_waves $simulate_bg", NULL);
    tclvareval("catch {", xctx->top_path, ".menubar entryconfigure Waves -background $simulate_bg}", NULL);
  }
}

/* R110 -- doc/claude/specs/results_selection.md section 3.1, issue 0509.
 *
 * A database is bound to the schematic that was current WHEN IT WAS READ:
 * raw->schname / raw->level, stamped by raw_read() and the other readers, and every name lookup is gated on that stamp still
 * matching the current hierarchy stack (sch_waves_loaded() in src/draw.c ->
 * get_raw_index(), in this file).  CITED BY SYMBOL: the two line numbers that
 * used to stand here rotted (CLAUDE.md; issue 1650 shifted this file's line
 * numbers, which is how they rotted).
 *
 * extra_rawfile(what == 1) dedupes: asking to READ a file that is already in
 * the registry only makes it current. Before R110 it left the stamp alone, so
 * reading a raw under cell A, opening cell B and re-reading the SAME path
 * there returned 1 while every `xschem raw index <name>` stayed -1 -- success
 * reported for a database in which not one signal resolved. `read` means "this
 * file is the current result, HERE", so the binding is refreshed against the
 * schematic that is current now. NOTHING IS RE-PARSED: the data is the file's,
 * only the binding is the read's.
 *
 * `xschem raw switch` deliberately does NOT do this (R111): switching is
 * navigation between things already bound, re-binding is what `read` is for --
 * the same separation doc/claude/specs/mixed_signal_signal_browser.md RULING
 * D5-7 makes when it keeps `raw switch` off the annotation array. NOR DOES A
 * DRAW: this runs only for a caller that set RAW_READ_REBIND (src/xschem.h),
 * i.e. the `raw read` / `raw table_read` / `raw vcd_read` verbs, never for the
 * graph walkers in src/draw.c that reach the same dedupe arm with `autoload`
 * while merely painting a rect (a graph rect with autoload= is left alone).
 *
 * IT RE-BINDS ONE ANALYSIS SLOT, NOT THE WHOLE RUN. The registry key is
 * (rawfile, sim_type) and a file holding a dc and a tran occupies two slots,
 * which the result model counts as ONE result; `read`ing one of them leaves the sibling
 * bound where it was. That boundary is R110's, deliberately: `read` names an
 * analysis, and the run-level gesture is item 3's `xschem raw select`. Recorded
 * in doc/claude/specs/results_selection.md section 3.1 so it is a stated edge
 * and not an unnoticed one.
 *
 * The case-mode prime is repeated for the reason raw_read() gives at its own
 * call: after the re-stamp the current schematic IS the raw's own one, so this
 * is the one moment the comparison is answerable -- and leaving it would let
 * raw_case_mode_schematic()'s descend arm REPLAY a verdict computed against
 * cell A as this design's answer. Crew ruling, recorded under R110. */
static void raw_restamp_design(void)
{
  int lev;
  if(!xctx->raw) return;
  /* ALREADY BOUND HERE -> LEAVE IT ALONE, and this guard is not a softening of
   * R110, it is what stops R110 creating the same blindness in the other
   * direction. sch_waves_loaded() accepts any stamp that is still ON the
   * current hierarchy stack, ancestors included (src/draw.c:2831-2838), so a
   * raw read at the top and re-read after a DESCEND is already the current
   * result here. Re-stamping it to the child would move the binding DOWN, and
   * measured on 2026-08-19 with the unconditional form: read at
   * hidlib/top (loaded=0), descend to leaf, re-read the same path
   * (loaded=1, raw_level 0 -> 1), ascend -- loaded=-1, `raw index v(n1)` -1.
   * The top-level design goes blind to its own results because it was re-read
   * one level down. The shipped descend path already treats the level as
   * load-bearing for exactly this reason: open_sub_schematic and hi_descend's
   * new-window arm follow their re-read with `xschem set raw_level <n>` to push
   * the stamp back UP (src/scheduler.c:12275-12297).
   * So: re-bind only what is not bound here. Crew refinement of R110, recorded
   * in doc/claude/specs/results_selection.md section 3.1 with this measurement. */
  lev = sch_waves_loaded();
  if(lev >= 0) {
    /* ...but the LEVEL half of the stamp is still refreshed, and this is not a
     * softening of the guard either: sch_waves_loaded() just told us WHERE on
     * the current stack the schname sits, and raw->level is supposed to be that
     * index. It can be stale and even ABOVE xctx->currsch -- read one level down
     * and then open that same schematic flat, and raw->level stays 1 while
     * currsch is 0. `xschem set raw_level` refuses to write such a value at all
     * (it bounds 0 <= n <= currsch, src/scheduler.c:12291), and the four ngspice
     * path builders in src/xschem.tcl (:4025, :4071, :4101, :4126) read the
     * field directly and hand back an EMPTY string instead of their normal `?`.
     * schname is left alone, so R110a's rule -- the binding does not move off
     * the stack -- is untouched. */
    if(xctx->raw->level != lev) xctx->raw->level = lev;
    return;
  }
  my_strdup2(_ALLOC_ID_, &xctx->raw->schname, xctx->sch[xctx->currsch]);
  xctx->raw->level = xctx->currsch;
  raw_case_mode_schematic(xctx->raw);
}

/* 1 when the LAST extra_rawfile(what == 1) call read a loaded table again in
 * place (issue 1657), else 0. It is cleared on entry of EVERY what == 1 call,
 * whichever arm the call then takes, and set by the spice read arm alone: a
 * call that goes through the table/vcd arm must not answer for an earlier
 * one (rows M-flag of tests/headless/test_raw_ascii_point_bounds.tcl). Read
 * right after the call by a caller that has to tell a re-read from a switch:
 * raw_select() here, and the `raw read` arm of src/scheduler.c through
 * extra_rawfile_reread(). */
static int raw_reread_in_place = 0;

int extra_rawfile_reread(void)
{
  return raw_reread_in_place;
}

/* what == 0: do nothing and return 0
 * what == 1: read another raw file and switch to it (make it the current one)
 *            if type == table use table_read() to read an ascii table
 *            if type == vcd use vcd_read() to read a Verilog VCD (section C of
 *            doc/claude/specs/mixed_signal_signal_browser.md)
 * what == 2: switch raw file. If filename given switch to that one,
 * else if filename is an integer switch to that raw file index,
 * else switch to next
 * what == 3: remove a raw file. If no filename given remove all
 * what == 4: print info
 * what == 5: switch back to previous
 * if bit 5 (32) of what is set do not issue warnings
 * if bit 6 (64), RAW_READ_REBIND, is set a what == 1 dedupe hit RE-BINDS the
 *   database to the current schematic (R110/R110c). Set by the `read` verbs in
 *   src/scheduler.c and by nothing in src/draw.c -- see src/xschem.h.
 * if bit 7 (128), RAW_READ_NAMED_TYPE, is set the request's own words named
 *   the type (issue 1657). Set by `raw read` and `raw select` when they carry
 *   a type word and by the annotate_op arm, never by src/draw.c -- see
 *   src/xschem.h.
 *
 * RETURN VALUE -- and for what == 1 it is deliberately NOT "the file was
 * parsed" (R112, doc/claude/specs/results_selection.md section 3.1, issue 0509).
 * 1 means the request was SATISFIED: after the call the requested database is
 * the current one. A `read` dedupes on (rawfile, sim_type) -- on rawfile alone
 * in the non-spice arm below, which has no type to compare -- so an
 * already-loaded file returns 1 with nothing re-parsed, having only been made
 * current -- and RE-STAMPED with the schematic that is current now IF the
 * caller set RAW_READ_REBIND (src/xschem.h) to say it is a user `read` gesture;
 * see raw_restamp_design() below. A caller that must know WHICH of the two
 * happened compares xctx->extra_raw_n across the call, as the -case option of
 * the `raw read` arm of src/scheduler.c does -- and, since issue 1657, also
 * asks extra_rawfile_reread(): the one hit that is read again (next
 * paragraph) parses the file and leaves the count where it was.
 * 0 means nothing changed: file not found, no such analysis in it, or no such
 * slot -- and on a failed read the previously current raw is restored.
 *
 * THE ONE HIT THAT IS READ AGAIN (issue 1657, the user's ruling of
 * 2026-11-21). A request that NAMED "op" (RAW_READ_NAMED_TYPE) and meets a
 * table that an untyped read took from the noise totals (Raw.totals_as_op)
 * reads the file again asking "op" and puts the result in the SAME slot: the
 * read comes first, the table that was loaded is replaced only when it
 * succeeded, the slot count does not move, and the two cursors move exactly as
 * a switch moves them. It never goes through the clear arm. THE BINDING IS THE
 * REPLACED TABLE'S when that table was bound on the current hierarchy stack
 * (R110a, raw_restamp_design() above): the reader stamps what it builds with
 * the sheet the request came from, and a request made inside an instance
 * would otherwise move the top-level design's results one level down, where
 * names resolve against the wrong root and from where the top goes blind on
 * the way back up (rows M-descend). A caller that must know the re-read
 * happened asks extra_rawfile_reread() right after the call (raw_select()
 * reads the flag itself). When that read FAILS the answer is 0 and nothing
 * moved: the table that was loaded is still loaded, the current one is still
 * current, both cursors are where they were -- unless the reader met a header
 * line it cannot read, which clears every table from inside the reader for
 * every file, this one included (read_dataset(); not this arm's to change).
 * Only THIS arm does it. The arm above, for the formats that are not spice
 * results, has no such table to meet (the mark is set by read_dataset() and by
 * nothing else) and is left as it was: keep the two in step in everything
 * else, and do not copy this into it.
 *
 * `file` is resolved ONCE at the top of the function by resolve_rawfile_path()
 * (util.c): a leading `~/` in C, then Tcl VARIABLE expansion by a C BYTE
 * SCANNER whose only Tcl call is Tcl_GetVar2Ex(). It is NOT evaluated -- issue
 * 0812, where each arm's own `subst { <file> }` meant a filename containing `}`
 * executed, and where the FIRST fix's `subst -nobackslashes -nocommands` was
 * refuted by `$a([exec ...])`. Every arm reads the resolved `f`, and the
 * extra_raw_arr registry is keyed on it, so read / switch / clear cannot
 * disagree about what a given spelling names.
 */
int extra_rawfile(int what, const char *file, const char *type, double sweep1, double sweep2)
{
  int i;
  int ret = 1;
  char f[PATH_MAX];
  int no_warning = what & 32;
  /* R110's opt-in re-bind. See RAW_READ_REBIND in src/xschem.h for why a `read`
   * from the scheduler re-binds and a `read` from a graph walker must not. */
  int user_read = what & RAW_READ_REBIND;
  /* issue 1657: the request's own words named the type. See RAW_READ_NAMED_TYPE
   * in src/xschem.h for who sets it and who must not. */
  int named_type = what & RAW_READ_NAMED_TYPE;

  what &= 0xf; /* remove the option bits (32 no_warning, 64 RAW_READ_REBIND, 128 RAW_READ_NAMED_TYPE) */
  if(what == 1) raw_reread_in_place = 0; /* for BOTH read arms below: see the flag */
  if(type && !type[0]) type = NULL; /* empty string as type will be considered NULL */

  dbg(1, "extra_rawfile(): what=%d, no_warning=%d, file=%s, type=%s\n",
      what, no_warning, file ? file : "<NULL>", type ? type : "<NULL>");
  if(what == 0) return 0;

  /* THE path resolution, ONCE, in ONE place, for every arm below (issue 0812).
   * Each arm used to do its own `tclvareval("subst {", file, "}", NULL)` --
   * six of them, four reachable with a metacharacter -- which BUILDS A TCL
   * SCRIPT out of the filename: a `}` in the name closed the brace group and
   * the rest of the name EXECUTED. resolve_rawfile_path() (util.c) treats the
   * path as DATA instead: `~/` in C, then a C byte scanner that recognises
   * `$name` / `${name}` / `$ns::name`, looks each up with Tcl_GetVar2Ex() and
   * copies every other byte through verbatim. There is no evaluator in it at
   * all -- not `subst` under any flags, which is what refuted the first
   * attempt. The `$netlist_dir` spelling the shipped graph attributes use
   * still resolves; nothing else in the name is interpreted.
   * ONE call, not one per arm, because the registry is KEYED on this string:
   * the read arms store it in raw->rawfile and the switch and clear arms
   * strcmp() against what was stored, so two resolutions that could ever
   * disagree would make `xschem raw clear $f` silently miss what
   * `xschem raw read $f` loaded.
   * The isonlydigit()/atoi() arms below deliberately keep reading the RAW
   * `file`, exactly as they did when their own subst result was never used --
   * their behaviour is unchanged.
   * NOTE the side effect that went away with the tclvareval: extra_rawfile()
   * no longer leaves the resolved path in the interpreter result. No caller
   * depended on it (the `raw` verb sets its own result immediately after, and
   * the `info` arm below is reached with file == NULL, so its
   * Tcl_AppendResult() listing is not touched). */
  if(file) resolve_rawfile_path(file, f, (int)S(f));
  else f[0] = '\0';

  /* allocate xctx->extra_raw_arr array */
  if(xctx->extra_raw_n >= xctx->extra_raw_size) {
    int old_size = xctx->extra_raw_size;
    xctx->extra_raw_size += 20; 
    my_realloc(_ALLOC_ID_, &xctx->extra_raw_arr, sizeof(Raw *) * xctx->extra_raw_size);
    memset(xctx->extra_raw_arr + old_size, 0, sizeof(Raw *) * (xctx->extra_raw_size - old_size));
  }

  /* if not already done insert base raw file (if there is one) into xctx->extra_raw_arr[0] */
  if(xctx->raw && xctx->extra_raw_n == 0) {
    dbg(1, "insert extra_raw_arr[0]\n");
    xctx->extra_raw_arr[xctx->extra_raw_n] = xctx->raw;
    xctx->extra_raw_n++;
  }
  /* **************** table_read / vcd_read ************* */
  /* The non-spice producers. `type` is the dispatch key that selects the reader, so a
   * VCD must declare sim_type "vcd" -- calling it "tran" would route it into the spice
   * raw parser below. Both readers share this arm because they share the whole registry
   * protocol: same "already loaded?" test, same insert, same restore-on-failure.
   * Which types land here is decided by raw_type_is_non_spice(), the same table that
   * read_rawfile_by_type() dispatches on, so the guard and the reader can never
   * disagree about a type (issue 0290).
   * See src/vcd_read.c and doc/claude/specs/mixed_signal_signal_browser.md section C. */
  if(what == 1 && xctx->extra_raw_n < xctx->extra_raw_size && file &&
     raw_type_is_non_spice(type)) {
    dbg(1, "extra_rawfile: %s_read: f=%s\n", type, f);
    for(i = 0; i < xctx->extra_raw_n; i++) {
      /* Skip an entry with no filename, the way the spice loop below skips one
       * with no sim_type: strcmp(NULL, f) here IS the SIGSEGV of issue 0306
       * part 1. The only thing that ever put such an entry in the registry --
       * table_read()'s orphan, adopted by the insert above -- is now fixed at
       * its source, so this is a backstop: the crash is a CONSEQUENCE of a
       * reader breaking the "answer 0 => xctx->raw is NULL" contract, and any
       * future reader with the same slip re-arms it. An entry with a NULL
       * rawfile can never legitimately match a filename, so skipping it is
       * behaviour-neutral for every state the registry can actually be in. */
      if(xctx->extra_raw_arr[i]->rawfile &&
         !strcmp(xctx->extra_raw_arr[i]->rawfile, f)) break;
    }
    if(i >= xctx->extra_raw_n) { /* file not already loaded: read it and switch to it */
      int read_ret = 0;
      Raw *save;
      save = xctx->raw;
      xctx->raw = NULL;
      /* dispatches on `type` and stamps raw->sim_type on success */
      read_ret = read_rawfile_by_type(f, &xctx->raw, type, no_warning, sweep1, sweep2);
      if(read_ret) {
        /* remember the type the CALLER asked for, not the one the reader ended
         * up storing -- see Raw.req_sim_type in xschem.h */
        if(xctx->raw) my_strdup(_ALLOC_ID_, &xctx->raw->req_sim_type, type);
        xctx->extra_raw_arr[xctx->extra_raw_n] = xctx->raw;
        xctx->extra_prev_idx = xctx->extra_idx;
        xctx->extra_idx = xctx->extra_raw_n;
        xctx->extra_raw_n++;
      } else {
        ret = 0; /* not found so did not switch */
        if(!no_warning) {
          dbg(0, "extra_rawfile() read: %s not found or no \"%s\" analysis\n", f, type);
        }
        if(xctx->extra_raw_n) { /* only restore if raw wiles were not deleted due to a failure in read_raw() */
          xctx->raw = save; /* restore */
          xctx->extra_prev_idx = xctx->extra_idx;
          update_waves_menu_cue(); /* the failed read's free_rawfile() greyed it; see above */
        }
      }
    } else { /* file found: switch to it */
      dbg(1, "extra_rawfile() %d read: found: switch to it\n", i);
      xctx->extra_prev_idx = xctx->extra_idx;
      xctx->extra_idx = i;
      xctx->raw = xctx->extra_raw_arr[xctx->extra_idx];
      /* R110: a USER read RE-BINDS. Non-spice (table/vcd) arm. The bit test is
       * the whole of U10's protection: draw.c gets here too. */
      if(user_read) raw_restamp_design();
    }
  /* **************** read ************* */
  } else if(what == 1 && xctx->extra_raw_n < xctx->extra_raw_size && file /* && type*/) {
    if(type) {
      if(!my_strcasecmp(type, "spectrum")) type = "ac";
      else if(!my_strcasecmp(type, "sp")) type = "ac";
    }
    for(i = 0; i < xctx->extra_raw_n; i++) {
      /* same NULL-rawfile skip as the non-spice loop above (issue 0306): this
       * one only ever survived the orphan because its sim_type test happens to
       * short-circuit first, which is luck, not a guard on the thing it reads */
      if(xctx->extra_raw_arr[i]->sim_type && xctx->extra_raw_arr[i]->rawfile &&
         !strcmp(xctx->extra_raw_arr[i]->rawfile, f) &&
         (!type || !strcmp(xctx->extra_raw_arr[i]->sim_type, type) )
        ) break;
    }
    if(i >= xctx->extra_raw_n) { /* file not already loaded: read it and switch to it */
      int read_ret = 0;
      Raw *save;
      save = xctx->raw;
      xctx->raw = NULL;
      /* same entry point as the arm above; raw_type_is_non_spice() is false here so it
       * resolves to raw_read(), but the choice is made in ONE place either way */
      read_ret = read_rawfile_by_type(f, &xctx->raw, type, no_warning, sweep1, sweep2);
      if(read_ret) {
        dbg(1, "extra_rawfile(): read %s %s, switch to it. raw->sim_type=%s\n", f,
          type ? type : "<NULL>", xctx->raw->sim_type ? xctx->raw->sim_type : "<NULL>");
        /* remember the type the CALLER asked for. It is NOT raw->sim_type: a
         * multi-point "Operating Point" raw read as "op" is stored as "dc", and
         * re-reading that file as "dc" can never match. See Raw.req_sim_type. */
        if(xctx->raw) my_strdup(_ALLOC_ID_, &xctx->raw->req_sim_type, type);
        xctx->extra_raw_arr[xctx->extra_raw_n] = xctx->raw;
        xctx->extra_prev_idx = xctx->extra_idx;
        xctx->extra_idx = xctx->extra_raw_n;
        xctx->extra_raw_n++;
      } else {
        ret = 0; /* not found so did not switch */
        if(!no_warning) {
          dbg(0, "extra_rawfile() read: %s not found or no \"%s\" analysis\n", f, type ? type : "<unspecified>");
        }
        if(xctx->extra_raw_n) { /* only restore if raw files were not deleted due to a failure in read_raw() */
          dbg(1, "extra_rawfile(): read: restore previous, extra_idx=%d\n",  xctx->extra_idx);
          xctx->raw = save; /* restore */
          xctx->extra_prev_idx = xctx->extra_idx;
          update_waves_menu_cue(); /* the failed read's free_rawfile() greyed it; see above */
        }
      }
    } else if(named_type && type && !strcmp(type, "op") && xctx->extra_raw_arr[i]->totals_as_op) {
      /* ISSUE 1657: THE HIT IS THE NOISE TOTALS AND THE REQUEST NAMED "op".
       * Read the file again, in place. The rule and what a failure leaves are
       * in this function's header ("THE ONE HIT THAT IS READ AGAIN"). The read
       * is the one the arm above makes for a file that is not loaded: the
       * current table is parked, the reader builds into xctx->raw, and a read
       * that fails disposes of what it built. */
      int read_ret = 0;
      int old_lev;
      Raw *old = xctx->extra_raw_arr[i];
      Raw *save = xctx->raw;
      dbg(1, "extra_rawfile() %d read: found the noise totals taken as op: read again\n", i);
      /* where on the current stack the table about to be replaced is bound,
       * or -1. sch_waves_loaded() is a predicate of xctx->raw, so the pointer
       * is lent for the call, as raw_select() lends it to raw_restamp_design(). */
      xctx->raw = old;
      old_lev = sch_waves_loaded();
      xctx->raw = NULL;
      read_ret = read_rawfile_by_type(f, &xctx->raw, type, no_warning, sweep1, sweep2);
      if(read_ret && xctx->raw) {
        my_strdup(_ALLOC_ID_, &xctx->raw->req_sim_type, type);
        /* THE BINDING STAYS WHERE IT WAS (R110a; this function's header). The
         * reader stamped the new table with the sheet the request came from.
         * When the replaced one was bound to an ancestor of that sheet the
         * stamp is put back, with the level sch_waves_loaded() found it at.
         * The schematic's verdict on the file's case mode was primed by the
         * reader against the sheet of the request, which is not this
         * table's: it goes back to "unknown" and is computed when the table's
         * own sheet is the current one again (raw_case_mode_schematic()). */
        if(old_lev >= 0 && old_lev != xctx->currsch && old->schname) {
          my_strdup2(_ALLOC_ID_, &xctx->raw->schname, old->schname);
          xctx->raw->level = old_lev;
          xctx->raw->sch_case_mode = RAW_CASE_UNKNOWN;
        }
        /* a read that succeeded cleared nothing, so slot i still holds `old`,
         * which may be the table that was current (`save`): it goes now */
        xctx->extra_raw_arr[i] = xctx->raw;
        free_rawfile(&old, 0, 1);
        xctx->extra_prev_idx = xctx->extra_idx;
        xctx->extra_idx = i;
        update_waves_menu_cue(); /* free_rawfile() greyed it under a live table */
        raw_reread_in_place = 1;
      } else {
        ret = 0;
        if(!no_warning) {
          dbg(0, "extra_rawfile() read: %s could not be read again as \"op\"\n", f);
        }
        if(xctx->extra_raw_n) { /* the registry survived: what was current stays current */
          xctx->raw = save;
          update_waves_menu_cue();
        }
      }
    } else { /* file found: switch to it */
      dbg(1, "extra_rawfile() %d read: found: switch to it\n", i);
      xctx->extra_prev_idx = xctx->extra_idx;
      xctx->extra_idx = i;
      xctx->raw = xctx->extra_raw_arr[xctx->extra_idx];
      /* R110: a USER read RE-BINDS. Spice arm -- THE ARM IS WRITTEN TWICE, and
       * that is half of why issue 0509 survived: patching one copy leaves the
       * defect alive for the other half of the file formats. Keep both in step,
       * bit test included -- EXCEPT the re-read of a table that holds the noise
       * totals (the arm above this one, issue 1657), which belongs to this
       * arm alone: the mark it tests is set only by the spice reader. */
      if(user_read) raw_restamp_design();
    }
  /* **************** switch ************* */
  } else if(what == 2 && xctx->extra_raw_n > 0) {
    if(file && type) {
      for(i = 0; i < xctx->extra_raw_n; i++) {
        dbg(1, "      extra_rawfile(): checking with %s\n",
            xctx->extra_raw_arr[i]->rawfile ? xctx->extra_raw_arr[i]->rawfile : "<NULL>");
        if(xctx->extra_raw_arr[i]->sim_type && xctx->extra_raw_arr[i]->rawfile &&
           !strcmp(xctx->extra_raw_arr[i]->rawfile, f) &&
           !strcmp(xctx->extra_raw_arr[i]->sim_type, type)
          ) break;
      }
      if(i < xctx->extra_raw_n) { /* if file found switch to it ... */
        dbg(1, "extra_rawfile() switch: found: switch to it\n");
        xctx->extra_prev_idx = xctx->extra_idx;
        xctx->extra_idx = i;
      } else {
        dbg(1, "extra_rawfile() switch: %s not found or no %s analysis\n", f, type ? type : "<NULL>");
        ret = 0;
      }
    } else if(file && isonlydigit(file) ) {
      i = atoi(file);
      if(i >= 0 && i < xctx->extra_raw_n) { /* if file found switch to it ... */
        dbg(1, "extra_rawfile() switch %d: found: switch %d to it\n", xctx->extra_idx, i);
        xctx->extra_prev_idx = xctx->extra_idx;
        xctx->extra_idx = i;
      } else {
        if(!no_warning) {
          dbg(0, "extra_rawfile() switch: %s not found or no %s analysis\n", f, type ? type : "<NULL>");
        }
        ret = 0;
      }
    } else { /* switch to next */
      xctx->extra_prev_idx = xctx->extra_idx;
      xctx->extra_idx = (xctx->extra_idx + 1) % xctx->extra_raw_n;
    }
    xctx->raw = xctx->extra_raw_arr[xctx->extra_idx];
  /* **************** switch back ************* */
  } else if(what == 5 && xctx->extra_raw_n > 0) {
    int tmp;
    tmp = xctx->extra_idx;
    xctx->extra_idx = xctx->extra_prev_idx;
    xctx->extra_prev_idx = tmp;
    xctx->raw = xctx->extra_raw_arr[xctx->extra_idx];
  /* **************** clear ************* */
  } else if(what == 3) {
    if(!file) { /* clear all */
      if(xctx->extra_raw_n == 0) ret = 0;
      for(i = 0; i < xctx->extra_raw_n; i++) {
        free_rawfile(&xctx->extra_raw_arr[i], 0, no_warning);
      }
      tcleval("array unset ngspice::ngspice_data");
      xctx->raw = NULL;
      xctx->extra_prev_idx = 0;
      xctx->extra_idx = 0;
      xctx->extra_raw_n = 0;
      my_free(_ALLOC_ID_, &xctx->extra_raw_arr);
      xctx->extra_raw_size = 0;
    } else if(file && isonlydigit(file)) {
      int n, found = 0;
      n = atoi(file);
      if(xctx->extra_raw_n > 0 ) {
        for(i = 0; i < xctx->extra_raw_n; i++) {
          if( i == n) {
            free_rawfile(&xctx->extra_raw_arr[i], 0, no_warning);
            found++;
            continue;
          }
          if(found) {
            xctx->extra_raw_arr[i - found] = xctx->extra_raw_arr[i];
          }
        }
        if(found != 0) {
          xctx->extra_raw_n -= found;
          xctx->extra_idx = 0;
          xctx->extra_prev_idx = 0;
          if(xctx->extra_raw_n) {
            xctx->raw = xctx->extra_raw_arr[0];
            /* free_rawfile() just painted the cue grey, and a database is still
             * current: repaint it from that one (see update_waves_menu_cue). */
            update_waves_menu_cue();
          } else {
            tcleval("array unset ngspice::ngspice_data");
            xctx->raw = NULL;
            my_free(_ALLOC_ID_, &xctx->extra_raw_arr);
            xctx->extra_raw_size = 0;
          }
        } else ret = 0;
      } else ret = 0;
    } else { /* clear provided file if found, switch to first in remaining if any */
      int found = 0;
      if(xctx->extra_raw_n > 0 ) {
        for(i = 0; i < xctx->extra_raw_n; i++) {
          /* the same NULL skips as the two lookup loops above (issue 0306): a
           * registry entry with no filename matches no filename, and the
           * sim_type strcmp() here had no guard at all */
          if(type && type[0] &&
              xctx->extra_raw_arr[i]->rawfile && xctx->extra_raw_arr[i]->sim_type &&
              !strcmp(xctx->extra_raw_arr[i]->rawfile, f) &&
              !strcmp(xctx->extra_raw_arr[i]->sim_type, type)
              ) {
            free_rawfile(&xctx->extra_raw_arr[i], 0, no_warning);
            found++;
            continue;
          } else if( !(type && type[0]) && xctx->extra_raw_arr[i]->rawfile &&
                     !strcmp(xctx->extra_raw_arr[i]->rawfile, f)) {
            free_rawfile(&xctx->extra_raw_arr[i], 0, no_warning);
            found++;
            continue;
          }
          if(found) {
            xctx->extra_raw_arr[i - found] = xctx->extra_raw_arr[i];
          }
        }
        if(found != 0) {
          xctx->extra_raw_n -= found;
          xctx->extra_idx = 0;
          xctx->extra_prev_idx = 0;
          if(xctx->extra_raw_n) {
            xctx->raw = xctx->extra_raw_arr[0];
            /* free_rawfile() just painted the cue grey, and a database is still
             * current: repaint it from that one (see update_waves_menu_cue). */
            update_waves_menu_cue();
          } else {
            tcleval("array unset ngspice::ngspice_data");
            xctx->raw = NULL;
            my_free(_ALLOC_ID_, &xctx->extra_raw_arr);
            xctx->extra_raw_size = 0;
          }
        } else ret = 0;
      } else ret = 0;
    }
  /* **************** info ************* */
  } else if(what == 4) {
    if(xctx->raw) {
      dbg(1, "extra_raw_n = %d\n", xctx->extra_raw_n);
      Tcl_AppendResult(interp, my_itoa(xctx->extra_idx), " current\n", NULL);
      for(i = 0; i < xctx->extra_raw_n; i++) {
        /* rawfile gets the same "<NULL>" treatment sim_type already had: a NULL
         * in the middle of Tcl_AppendResult()'s vararg list TERMINATES it, so
         * one such entry would silently truncate the whole listing -- blinding
         * the probe the 0306 checks use (issue 0306) */
        Tcl_AppendResult(interp, my_itoa(i), " ",
            xctx->extra_raw_arr[i]->rawfile ? xctx->extra_raw_arr[i]->rawfile : "<NULL>", " ",
            xctx->extra_raw_arr[i]->sim_type ? xctx->extra_raw_arr[i]->sim_type : "<NULL>", "\n",  NULL);
      }
    }
  } else {
    ret = 0;
  }
  return ret;
}

/* ===========================================================================
 * R301 -- `xschem raw select <file> [<type>]`: THE RUN-LEVEL SELECTION VERB
 * doc/claude/specs/results_selection.md section 5, driver ruling D-A
 * (doc/claude/results_batch/DECISIONS.md).
 * ===========================================================================
 *
 * WHAT IT IS. "This is the result I am working against now." `read` is "get
 * this file into memory" and `switch` is navigation between things already
 * bound; only `select` is allowed to be a user-facing gesture with a message,
 * a history push and a persistence write (all three of which are Tcl, in
 * results::select -- R302, and NOT here).
 *
 * NO NEW DATA STRUCTURE (R113) AND NO NEW TOP-LEVEL COMMAND (R114). The
 * selection is xctx->extra_idx and nothing else, and the verb lands in the
 * existing `raw` arm of the dispatcher. Nothing here clears (R301(3), F7):
 * accumulating databases is this design's declared cost.
 *
 * IT IS ONE extra_rawfile() CALL, DELIBERATELY. R301 spells the semantics as
 * "already in the registry -> extra_rawfile(2) plus a re-stamp; otherwise
 * extra_rawfile(1)", and the what == 1 dedupe arm with RAW_READ_REBIND set IS
 * that first branch, byte for byte: it sets extra_prev_idx/extra_idx/xctx->raw
 * exactly as the what == 2 by-name arm does and then re-stamps (R110/R110c).
 * Routing through one call rather than two buys three things measured to
 * matter here:
 *   - NO THIRD COPY OF THE "is this file already loaded?" LOOP. The rule is
 *     written twice already (rawfile alone for table/vcd, rawfile+sim_type for
 *     spice) and that duplication is half of why issue 0509 survived. A verb
 *     that asks the question itself would make it three.
 *   - NO L10 TRAP. `xschem raw switch <path>` with no type does not fail, it
 *     falls through to the by-index arm and switches to the NEXT database
 *     (src/save.c, what == 2, `file && type` guard). Pre-testing with a
 *     by-name switch would inherit that; the what == 1 spice loop matches on
 *     the filename alone when type is NULL, so `raw select <path>` with no
 *     type finds the already-loaded slot instead of stepping the cursor.
 *   - the sim_type aliasing (spectrum/sp -> ac) stays in one place.
 *
 * THE THREE-VALUED RETURN (R301, and the distinction R112 says `read` should
 * have had): 2 = selected by SWITCH (it was already loaded, nothing parsed),
 * 1 = selected by READ (a file was parsed: a slot was added, or -- the one
 * exception, issue 1657 -- a select that NAMED "op" met a table holding the
 * noise totals and the file was read again into that table's slot),
 * 0 = refused, nothing changed.
 * WHICH of the two happened is computed the way extra_rawfile()'s own header
 * prescribes -- compare xctx->extra_raw_n across the call -- with the one
 * correction that comparison needs: the FIRST read into a context that has a
 * base raw and an empty registry also ADOPTS that base into slot 0
 * (src/save.c, "insert extra_raw_arr[0]"), so the count moves by one for a
 * reason that has nothing to do with this file. Predicting the adopt is the
 * whole of it, and without it a select-by-switch into a fresh context reports
 * itself as a read. This is also why T-A is worded "present exactly once in
 * the registry and current" rather than "adds exactly one slot".
 *
 * R301a -- CREW RULING, 2026-08-19 (results batch item 3). SELECT IS A
 * RUN-LEVEL GESTURE: IT RE-BINDS EVERY SLOT OF THE CHOSEN RUN, not only the
 * analysis named. U11 rules that one run produces one result and that
 * analyses are DIMENSIONS INSIDE a result, while the engine's registry key is
 * (rawfile, sim_type) -- so one multi.raw holding a dc and a tran is two slots
 * and one result. R110's own boundary note in spec section 3.1 already assigns
 * this to `select`: "read is an analysis-level verb ... re-binding every slot
 * of the chosen run is that verb's job under U11". Without it, selecting the
 * run in cell B leaves the sibling analysis answering -1 to every name there,
 * and `raw switch`ing to it (navigation, which by R111 does not re-bind) puts
 * the user on a blind database inside the result they just chose. With it,
 * `select` is measurably more than `read` with a different return encoding.
 * The re-stamp is raw_restamp_design(), so R110a's guard applies to each
 * sibling in turn: a slot already bound somewhere on the current stack is left
 * alone.
 *
 * R301b -- CREW RULING. <type> IS OPTIONAL. R301 calls it "required, or resolve
 * the index from results::list first" because it assumed the what == 2 by-name
 * loop (L10). This verb does not use that loop, so a caller holding only a
 * path -- which is exactly what results::select is handed, and what the MRU and
 * the persistence slot store -- gets the already-loaded slot for that path
 * without having to resolve its analysis first. An explicit type still selects
 * a NAMED analysis of the run, and is still required to READ a file that is not
 * loaded yet if it is a table or a VCD (the reader dispatch, issue 0290).
 *
 * WHAT IT DOES NOT DO. It does not free anything, with one exception: a Raw
 * the caller may still hold a SPICE_DATA * into is not freed by a selection --
 * except the table holding the noise totals that a select NAMING "op" has
 * read again (issue 1657; R301 of the selection spec states the exception):
 * that table is replaced in its slot and freed, and the select answers 1. A
 * cached SPICE_DATA * still belongs to ONE Raw and a selection reassigns
 * xctx->raw, so a pointer cached across a select silently reads the OTHER
 * database (L5), or after that one re-read a freed one.
 * Nothing here caches one. It does not redraw, does not `update`, and does not
 * touch the annotation array (L7): every side effect a human can see belongs
 * to results::select (R302).
 */
/* Put the registry cursor back exactly where the caller found it.
 *
 * FIXER ROUND (results batch item 3): extra_rawfile()'s two restore-on-failure
 * arms put xctx->raw back and then do `xctx->extra_prev_idx = xctx->extra_idx;`
 * -- which silently destroys the switch-back cursor. R113 rules that THE
 * SELECTION IS extra_idx AND extra_prev_idx, and T-D says a failed selection
 * leaves the previous selection intact, so a refused `select` has to put both
 * halves back. It is done HERE, in the user-facing verb, and not in
 * extra_rawfile()'s shared failure path: `xschem raw read` has the same wart and
 * repairing it there is R112's item with R112's audit, not this one's.
 *
 * Guarded on the registry having survived the failed read at all: read_rawfile()
 * can dispose of every database on its way out (extra_rawfile() tests
 * `if(xctx->extra_raw_n)` for exactly that reason), and then `before` is a
 * dangling pointer and the saved indices name nothing. */
static void raw_select_undo(Raw *before, int idx_before, int prev_before)
{
  if(xctx->extra_raw_n > 0 && idx_before >= 0 && prev_before >= 0 &&
     idx_before < xctx->extra_raw_n && prev_before < xctx->extra_raw_n) {
    xctx->raw = before;
    xctx->extra_idx = idx_before;
    xctx->extra_prev_idx = prev_before;
  }
}

int raw_select(const char *file, const char *type)
{
  int i, n_before, adopt, ret, idx_before, prev_before, is_read;
  Raw *cur, *sib, *raw_before;
  const char *want_type;
  char f[PATH_MAX];
  char resolved[PATH_MAX];
  char curtype[256];
  char cmd[PATH_MAX + 100];

  if(!file || !file[0]) return 0;
  if(type && !type[0]) type = NULL; /* L6: an empty type is NULL, and NULL means
                                     * "any analysis of this file" to the spice
                                     * dedupe loop -- never a type of "" */
  want_type = type; /* the type the CALLER named, kept because the typeless arm
                     * below fills `type` in from the current database */

  /* FIXER ROUND -- A LEADING `~/` IS EXPANDED, the way `xschem raw_read` expands
   * it (src/scheduler.c, the raw_read arm's `regsub {^~/}`). `select` is the verb
   * meant to front-end those ~293 launcher sites, so `~/x.raw` must not be the one
   * spelling that works for raw_read and fails here: extra_rawfile() only runs Tcl
   * `subst`, which does not expand `~`. Doing it with the same regsub also means
   * both verbs store the SAME spelling, so a slot read by one is found by the
   * other -- the registry dedupes by strcmp, and a `~` slot beside a `$HOME` slot
   * would be two runs of one file (the two-spellings measurement in the receipt). */
  my_snprintf(cmd, S(cmd), "regsub {^~/} {%s} {%s/}", file, home_dir);
  tcleval(cmd);
  my_strncpy(f, tclresult(), S(f));

  /* the spelling extra_rawfile() will actually compare against the registry: it
   * substs its file argument first, so the test below has to ask the same
   * question the dedupe loop asks, not a different one. */
  tclvareval("subst {", f, "}", NULL);
  my_strncpy(resolved, tclresult(), S(resolved));

  /* FIXER ROUND -- R301b, A TYPELESS SELECT PREFERS THE ANALYSIS YOU ARE ON.
   * The what == 1 spice dedupe matches on the filename ALONE when the type is
   * NULL, so with one run read twice (a dc plot and a tran plot of one file are
   * two slots and one result, U11) a bare `raw select <path>` finds the FIRST
   * slot of that file -- not the one that is current. Measured before this fix:
   * read multi.raw dc, read multi.raw tran, `raw select multi.raw` -> sim_type
   * went tran -> dc and `raw index v(m2)` went 1 -> -1. The user asked to select
   * the run they were plotting from and lost the analysis inside it, and R301b
   * makes <type> optional precisely so item 4 can pass a bare path (the MRU and
   * the persistence slot store a path only). Naming the current slot's own type
   * makes the dedupe land on it; every other input is unaffected, because the
   * arm only fires when the current database already IS the file asked for. */
  if(!type && xctx->raw && xctx->raw->rawfile && xctx->raw->sim_type &&
     !strcmp(xctx->raw->rawfile, resolved)) {
    /* copied out, not aliased: `type` is handed to extra_rawfile(), which may
     * my_strdup() over sim_type on a read path */
    my_strncpy(curtype, xctx->raw->sim_type, S(curtype));
    type = curtype;
  }

  /* the base-raw adoption extra_rawfile() is about to do, predicted; see above */
  adopt = (xctx->raw && xctx->extra_raw_n == 0) ? 1 : 0;
  n_before = xctx->extra_raw_n;
  idx_before = xctx->extra_idx;
  prev_before = xctx->extra_prev_idx;
  raw_before = xctx->raw;
  /* issue 1657: RAW_READ_NAMED_TYPE only for a type the CALLER named. The type
   * filled in just above from the current table is the engine's own word, and
   * a select that named none must show a loaded table as it stands. */
  ret = extra_rawfile(1 | RAW_READ_REBIND | (want_type ? RAW_READ_NAMED_TYPE : 0), f, type, -1.0, -1.0);
  dbg(1, "raw_select(): file=%s type=%s rc=%d n %d -> %d adopt=%d\n",
      f, type ? type : "<NULL>", ret, n_before, xctx->extra_raw_n, adopt);
  if(!ret) {
    /* refused: extra_rawfile() restored the previous current database and said
     * why on the debug channel -- but it also clobbered extra_prev_idx, so T-D
     * needs the undo below. */
    raw_select_undo(raw_before, idx_before, prev_before);
    return 0;
  }
  /* ...or the one loaded table that is read again in place (issue 1657): a
   * select that named "op" and met the noise totals has parsed a file and
   * freed a table, so it answers what a read answers. The one exception to
   * "a select never frees and answers 2"; R301 of the selection spec has it. */
  is_read = (xctx->extra_raw_n - n_before - adopt) > 0 || raw_reread_in_place;

  /* FIXER ROUND -- AN EXPLICIT NON-SPICE TYPE STILL NAMES ONE ANALYSIS (R301b).
   * The non-spice what == 1 arm dedupes on the filename ALONE (it has to: a
   * table or a VCD has no sim_type of its own until the reader stamps one), so
   * `raw select <an ngspice raw> table` FOUND the tran slot and answered 2 --
   * a successful selection of an analysis that is not in the registry, which
   * item 4 would then push onto the MRU and write to disk as a (path, type)
   * pair naming no slot. Measured before this fix: `raw select an.raw table`
   * -> 2 with `raw_query sim_type` still `tran`. The other direction needs no
   * guard: a spice type goes through the spice loop, which compares sim_type
   * and refuses by itself. Only a switch can land here -- a READ with a
   * non-spice type is dispatched by that same token and stamps it (see
   * read_rawfile_by_type()), so it cannot disagree. */
  if(!is_read && want_type && raw_type_is_non_spice(want_type) &&
     (!xctx->raw || !xctx->raw->sim_type || strcmp(xctx->raw->sim_type, want_type))) {
    dbg(0, "raw_select(): %s is loaded, but not as a \"%s\" database\n", f, want_type);
    raw_select_undo(raw_before, idx_before, prev_before);
    return 0;
  }
  /* R301a: the rest of the RUN. Same file, other analyses. */
  cur = xctx->raw;
  if(cur && cur->rawfile) {
    for(i = 0; i < xctx->extra_raw_n; i++) {
      sib = xctx->extra_raw_arr[i];
      if(!sib || sib == cur) continue;
      /* the engine dedupes by strcmp on the stored spelling and so does this:
       * two spellings of one path (`a/../b.raw` vs `b.raw`) are two runs to the
       * registry, here as everywhere else. Measured, not promised. */
      if(!sib->rawfile || strcmp(sib->rawfile, cur->rawfile)) continue;
      /* raw_restamp_design() reads xctx->raw (through sch_waves_loaded(), which
       * is a xctx->raw predicate), so the pointer is lent for the call and put
       * back immediately. Nothing between the two assignments can redraw: no
       * update, no after, no Tcl (L7). */
      xctx->raw = sib;
      raw_restamp_design();
      xctx->raw = cur;
    }
  }
  return is_read ? 1 : 2;
}

/* ===========================================================================
 * CASE MODE -- one parser, one publish-key rule (casemode batch item 1)
 * doc/claude/specs/raw_case_mode.md
 * ===========================================================================
 */

/* The one place a mode token becomes the Raw.case_sensitive boolean, so
 * `xschem raw read -case <mode>` and `xschem raw case <mode>` cannot disagree
 * about what a word means.
 *
 * `preserve` maps to 0, not 1, and that is the point of the boolean: preserve
 * keeps the FILE's spelling, it does not make `EN` and `en` two signals. Only
 * `distinguish` does, and only there can a case-insensitive fallback return the
 * wrong vector. 0/1 are accepted so `xschem raw case [xschem raw case]`
 * round-trips.
 * Returns -1 for an unknown token; the caller reports it rather than guessing. */
int raw_case_mode_parse(const char *mode)
{
  if(!mode || !mode[0]) return -1;
  if(!strcmp(mode, "distinguish") || !strcmp(mode, "1")) return 1;
  if(!strcmp(mode, "fold") || !strcmp(mode, "preserve") || !strcmp(mode, "0")) return 0;
  return -1;
}

/* ===========================================================================
 * ngspice::ngspice_data IS A LAZY VIEW OVER get_raw_index()
 * casemode batch item 5b -- DECISIONS.md D3, doc/claude/specs/raw_case_mode.md
 * section 13. SUPERSEDES DESIGN_REVISION.md section 6 ("keys stay folded") and
 * this file's own interim ngspice_data_key()/ngspice_data_publish(), both gone.
 * ===========================================================================
 *
 * WHAT CHANGED. The publishers used to walk nvars and do one Tcl_SetVar2 per
 * variable under a FOLDED key, duplicating in Tcl a database that already
 * exists in C. They now do two Tcl_SetVar2 calls (the `n vars` / `n points`
 * sentinels) and arm a READ TRACE. A read of $ngspice::ngspice_data(v(EN))
 * runs get_raw_index_in() on the publishing database and materialises that one
 * element. Consequences, in the order they matter:
 *
 *   - ONE LOOKUP AUTHORITY. The Tcl backannotation procs had their own ladder
 *     -- their own `string tolower`, their own `v(...)` wrap. Those are DELETED
 *     (src/xschem.tcl), not ported: the array read IS the authority call now.
 *   - NO KEYS, SO NO KEY COLLISIONS. Under `distinguish` a database may hold
 *     both `v(EN)` and `v(en)`; the folded key collapsed them onto one and one
 *     value could not be published at all. Both now resolve, each to its own
 *     value, exactly as `xschem raw value` already did.
 *   - THE MODE DISAPPEARS FROM BACKANNOTATION. A query carries the schematic's
 *     own spelling and the ladder decides: `distinguish` exact-matches,
 *     `fold`/`preserve` fall through to the folded rung. No branch anywhere
 *     asks what mode we are in.
 *
 * PINNED TO THE PUBLISHER, NOT TO xctx->raw. The eager array froze one
 * database's numbers; nd_view.raw keeps that property. See get_raw_index_in().
 *
 * MEASURED, AND IT DECIDES THE DESIGN: unsetting the array DESTROYS THE TRACE.
 * `array unset ngspice::ngspice_data`, Tcl's `unset`, and C's Tcl_UnsetVar all
 * remove every trace on the variable (tcl 8.6.14, measured; the manual is not
 * explicit). Three things follow, and all three are wanted:
 *   1. the five existing clear sites (save.c x3, callback.c, scheduler.c) need
 *      no edit at all -- an unset IS the trace reset, and after it nothing
 *      resolves lazily until a publisher arms again;
 *   2. so arming must (re)install the trace every time, which it does;
 *   3. ngspice::read_raw_dataset (ngspice_backannotate.tcl), the THIRD
 *      publisher and a pure-Tcl one, opens with `unset -nocomplain var`
 *      through an `upvar` alias -- so it disarms this view before writing its
 *      own keys, and the two publishers cannot interleave. That was the one
 *      hazard worth measuring before writing any of this.
 *
 * THE ARRAY MUST STILL EXIST: actions.c:4081 uses
 * `info exists ngspice::ngspice_data` as "is an operating point loaded?", and a
 * traced-but-undefined array answers 0 (measured). The `n vars` / `n points`
 * sentinels stay real elements and are what makes it answer 1.
 *
 * ENUMERATION IS SUPPORTED, not merely mitigated. D3 assumed nothing in the
 * tree does `array names`; six sites in four files do, plus one whole-array
 * `upvar`. A TCL_TRACE_ARRAY callback DROPS EVERY MATERIALISED KEY AND REBUILDS
 * from names[], so `array names` / `array get` / `array size` answer exactly
 * {the database's own spellings} + {the two sentinels}, however many
 * odd-spelled reads happened first and whatever `raw rename` did since.
 * test_wave_cursor_crossdb's XC54 counts that set.
 *
 * A READ TRACE FIRES ON EVERY READ, INCLUDING FOR AN ELEMENT THAT ALREADY
 * EXISTS. Measured on tcl 8.6.14, and the opposite of what the first cut of this
 * comment (and spec section 13.6, and the receipt) claimed -- corrected in the
 * item-5b fix round after a reviewer measured it:
 *   set ::ngspice::ngspice_data(v(In)) BOGUS   ;# then read it back -> the
 *   NUMBER, not BOGUS: the trace fired again and re-resolved the element.
 * Two consequences, both DECLARED rather than papered over:
 *   - a materialised element is NOT a cache. It is RE-RESOLVED against the
 *     pinned database on every read, so it cannot go stale while the name still
 *     resolves. What it does keep is its LAST value once the name stops
 *     resolving (a `raw rename` out from under it): the trace has nothing to
 *     answer with and leaves the element alone. That is the one staleness a lazy
 *     view does not fix, and CS100e/CS100f are about exactly it.
 *   - a Tcl WRITE into the array while the view is armed is silently discarded
 *     on the next read. The eager array accepted such a write until the next
 *     publish. Nothing in the tree writes it (the two C publishers and the
 *     pure-Tcl one all own the whole array), so this is documented, not fixed.
 * The read arm below therefore records a materialised key only when the element
 * DID NOT ALREADY EXIST -- without that, a repeat read appended one strdup'd key
 * per read and the list grew without bound (measured: 200000 repeat reads of one
 * element grew RSS by 7808 kB, ~40 bytes a read, on the schematic redraw path).
 * Spec section 13. */

typedef struct {
  Raw *raw;      /* the publishing database, or NULL for "disarmed" */
  int prec;      /* significant digits, i.e. the `%.*g` the publisher used */
  char **mkey;   /* every key the read trace has MATERIALISED, see below */
  int nmkey;
  int smkey;
} NdView;

static NdView nd_view = {NULL, 4, NULL, 0, 0};

/* Forget everything. Called when the array (and with it our trace) is
 * destroyed, and when the publishing database is freed. */
static void nd_view_reset(void)
{
  int i;
  for(i = 0; i < nd_view.nmkey; ++i) my_free(_ALLOC_ID_, &nd_view.mkey[i]);
  if(nd_view.mkey) my_free(_ALLOC_ID_, &nd_view.mkey);
  nd_view.mkey = NULL;
  nd_view.nmkey = nd_view.smkey = 0;
  nd_view.raw = NULL;
}

/* free_rawfile() calls this before it frees `raw`: a view pinned to a database
 * that no longer exists must not resolve anything, and nd_view.raw must never
 * be a dangling pointer. The array's already-materialised elements are left
 * alone -- they are exactly as stale as the eager array's were after the same
 * free, and inventing a new clear here would move rows for an unrelated
 * reason. */
void ngspice_data_forget(Raw *raw)
{
  if(raw && nd_view.raw == raw) nd_view_reset();
}

/* `xschem raw view_keys`: how many elements the view has materialised. Only a test
 * asks. See the declaration in xschem.h for why it has to exist. */
int ngspice_data_nkeys(void)
{
  return nd_view.nmkey;
}


/* Remember a key the read trace created, so enumeration can throw it away
 * again. Every materialised key is recorded, not just the odd-spelled ones:
 * `raw rename` / `raw del` / `raw add` move names[] under a view that is still
 * armed, and an element materialised before the move would otherwise outlive
 * the name it came from and be counted by `array names`. */
static void nd_view_record_key(const char *key)
{
  if(nd_view.nmkey >= nd_view.smkey) {
    nd_view.smkey = nd_view.smkey ? nd_view.smkey * 2 : 8;
    my_realloc(_ALLOC_ID_, &nd_view.mkey, (size_t)nd_view.smkey * sizeof(char *));
  }
  nd_view.mkey[nd_view.nmkey] = NULL;
  my_strdup2(_ALLOC_ID_, &nd_view.mkey[nd_view.nmkey], key);
  nd_view.nmkey++;
}

/* Drop one key from the materialised list, because the element it names is gone:
 * a script unset it. Order is not meaningful, so the tail fills the hole. */
static void nd_view_forget_key(const char *key)
{
  int i;
  for(i = 0; i < nd_view.nmkey; ++i) {
    if(nd_view.mkey[i] && !strcmp(nd_view.mkey[i], key)) {
      my_free(_ALLOC_ID_, &nd_view.mkey[i]);
      nd_view.mkey[i] = nd_view.mkey[nd_view.nmkey - 1];
      nd_view.mkey[nd_view.nmkey - 1] = NULL;
      nd_view.nmkey--;
      return;
    }
  }
}

/* Format one variable the way the publisher that armed us would have.
 *
 * BARE sprintf, not my_snprintf, and that is load-bearing: my_snprintf() is the
 * hand-rolled formatter in util.c and always was -- 1608 deleted the
 * never-compiled `#ifdef HAS_SNPRINTF` vsnprintf arm that suggested otherwise --
 * and it copies the conversion spec verbatim and cannot see a `*`. Given
 * "%.*g" it reads the double out of the varargs and then lets libc's own
 * sprintf go looking for a precision argument that is no longer there. The
 * cursor-B publisher this replaces already used bare sprintf for exactly this
 * format.
 *
 * The price of bare sprintf is that the 100 bytes are NOT ample: `prec` is the
 * publisher's, and for the cursor-B publisher that is xctx->ev_precision, which
 * a .sch/.sym `tcleval(...)`, an rc file or any script can set. Bounded with
 * clamp_prec_g (issue 1606); no literal bytes in the format, so the whole buffer
 * is the conversion's and the ceiling is 91. */
static void nd_view_set(const char *key, int idx)
{
  char s[100];
  sprintf(s, "%.*g", clamp_prec_g(nd_view.prec, S(s)), nd_view.raw->cursor_b_val[idx]);
  Tcl_SetVar2(interp, "ngspice::ngspice_data", key, s, TCL_GLOBAL_ONLY);
}

/* THE PUBLISHING DATABASE MUST BELONG TO THE WINDOW ASKING.
 *
 * `ngspice::ngspice_data` used to be in tctx::global_array_list, i.e. per-window
 * Tcl state that a tab/window switch snapshotted and restored. That is fatal to a
 * traced array -- the restore's `unset` DESTROYS the trace (the same measured fact
 * this whole design rests on) and re-created a frozen eager copy, so after one
 * Ctrl-T the overlay read `?` for every node. The array is no longer in that list
 * (src/xschem.tcl); it is C-owned derived state, and the trace now survives a
 * context switch.
 *
 * What the list membership DID buy was per-window isolation: a window that never
 * annotated saw an empty array. This guard buys it back, without a per-window
 * snapshot -- the view answers only while the publishing Raw is still reachable
 * from the CURRENT context, i.e. it is xctx->raw or one of xctx->extra_raw_arr[].
 * A sibling window with its own (or no) database therefore reads `?`, and
 * switching back to the publisher's window resolves again, live. This is NOT the
 * "follows xctx->raw" behaviour CS103c2/CS103d/CS103h forbid: two databases loaded
 * in one window are both reachable, so making the OTHER one current changes no
 * answer -- the view still resolves through the publisher.
 *
 * The two bookkeeping sentinels are plain elements of one global Tcl array, so
 * `info exists ngspice::ngspice_data` (actions.c) still answers 1 in a sibling
 * window that never annotated. Declared in spec section 13.7: it costs that
 * window the automatic cursor-B backannotation on descend, and nothing else. */
static int nd_view_owned(void)
{
  int i;
  if(!xctx) return 0;
  if(xctx->raw == nd_view.raw) return 1;
  for(i = 0; i < xctx->extra_raw_n; ++i) {
    if(xctx->extra_raw_arr && xctx->extra_raw_arr[i] == nd_view.raw) return 1;
  }
  return 0;
}

static int nd_view_resolvable(void)
{
  return nd_view.raw && nd_view.raw->cursor_b_val && nd_view.raw->nvars > 0 &&
         nd_view_owned();
}

/* `xschem raw view_armed`: 1 while an indexed read of ngspice::ngspice_data IS a
 * call into the one lookup authority for THIS window. 0 means the array is a plain
 * Tcl array that no C view owns -- which is exactly the state the pure-Tcl third
 * publisher (ngspice::read_raw_dataset) leaves it in, and the state ngspice::lookup
 * has to know about before it may fall back. Declared in xschem.h. */
int ngspice_data_armed(void)
{
  return nd_view_resolvable() ? 1 : 0;
}

/* Throw away every element a read (or a previous enumeration) materialised, and
 * with it our record of them. The two sentinels are written by the arm, not by the
 * trace, so they are not in this list and survive -- which is what keeps
 * `info exists ngspice::ngspice_data` answering 1.
 *
 * Two callers, and the second is what makes the ownership guard above complete:
 * enumeration drops before it rebuilds, and a read from a window that does NOT own
 * the publishing database drops so that a value materialised in the OWNING window
 * cannot answer here. Without that second call the guard only stopped NEW
 * resolutions -- measured: a sibling window still read `0` for a net whose element
 * the publisher's window had already materialised.
 *
 * THE LIST IS DETACHED BEFORE THE FIRST UNSET, and that is not tidiness.
 * MEASURED: Tcl suppresses a variable's traces only for the element whose trace is
 * running, so unsetting a DIFFERENT element from inside one delivers our own
 * TCL_TRACE_UNSETS callback re-entrantly -- which used to run nd_view_forget_key()
 * (or, before this fix round, nd_view_reset()) on the very list being walked, so
 * the walk skipped an entry and left a materialised element behind that then
 * answered in the wrong window (measured: `In` survived, and read `0`, in a sibling
 * window). Detached, a re-entrant callback finds an empty list and can do no harm.
 * The suppressed case is the one element that needs no callback anyway. */
static void nd_view_drop_materialised(void)
{
  char **k = nd_view.mkey;
  int n = nd_view.nmkey, i;
  nd_view.mkey = NULL;
  nd_view.nmkey = nd_view.smkey = 0;
  for(i = 0; i < n; ++i) {
    if(!k[i]) continue;
    Tcl_UnsetVar2(interp, "ngspice::ngspice_data", k[i], TCL_GLOBAL_ONLY);
    my_free(_ALLOC_ID_, &k[i]);
  }
  if(k) my_free(_ALLOC_ID_, &k);
}

static char *ngspice_data_trace(ClientData cd, Tcl_Interp *ip,
                                const char *n1, const char *n2, int flags)
{
  int i, idx;
  (void)cd; (void)ip; (void)n1;
  if(flags & TCL_TRACE_UNSETS) {
    /* THE TRACE IS ON THE ARRAY WITH name2 == NULL, so this arm fires for an
     * unset of ONE ELEMENT as well as for the destruction of the whole array.
     * Only the second one takes our trace with it, and only the second one may
     * reset the view: `unset arr(v(In))` used to disarm everything while leaving
     * the sentinels (hence `info exists` == 1) behind, so nothing resolved lazily
     * any more and enumeration stopped being rebuilt -- measured before the fix.
     * A single element just leaves the materialised list, so a later enumeration
     * does not try to unset a key that is already gone. */
    if(n2 && n2[0]) {
      nd_view_forget_key(n2);
      return NULL;
    }
    nd_view_reset();               /* the array went away, and so did this trace */
    return NULL;
  }
  if(!nd_view_resolvable()) {
    /* ARMED, BUT NOT FOR THIS WINDOW. nd_view_owned() said no, so a value some
     * other window's read materialised must not be able to answer here either --
     * drop the lot. (nd_view.raw == NULL is the other, deliberately different,
     * case: free_rawfile() disarmed us and leaves the elements exactly as stale as
     * the eager array's were, see ngspice_data_forget().) */
    if(nd_view.raw) nd_view_drop_materialised();
    return NULL;
  }
  if(flags & TCL_TRACE_ARRAY) {
    /* somebody asked for the whole array: array names / get / size. THROW AWAY
     * EVERY MATERIALISED KEY FIRST, then rebuild from names[]. Rebuilding is
     * what makes enumeration authoritative rather than a record of which
     * spellings happened to be read earlier: the odd-spelled ones go (a folded
     * read of `v(MidNode)` left a real `v(midnode)` element behind), and so do
     * exact ones whose name the database no longer has. The two bookkeeping
     * entries are set by the arm, not by the trace, so they are not in this
     * list and survive. Setting and unsetting elements from inside the array's
     * own trace is safe: Tcl suppresses the variable's traces while one runs. */
    nd_view_drop_materialised();
    /* re-checked, because the drop unsets elements and a re-entrant unset callback
     * (see nd_view_drop_materialised) is allowed to have disarmed us */
    if(!nd_view_resolvable()) return NULL;
    for(i = 0; i < nd_view.raw->nvars; ++i) {
      if(!nd_view.raw->names || !nd_view.raw->names[i]) continue;
      /* through the ladder, not through `i`: two byte-identical stored names
       * (upstream 0073 writes duplicate columns) share one key, and the key
       * must hold what a lazy read of that name would hold -- the FIRST
       * column, which is what raw->table's XINSERT_NOREPLACE recorded. */
      idx = get_raw_index_in(nd_view.raw, nd_view.raw->names[i], NULL);
      if(idx < 0 || idx >= nd_view.raw->nvars) idx = i;
      nd_view_set(nd_view.raw->names[i], idx);
      nd_view_record_key(nd_view.raw->names[i]);
    }
    return NULL;
  }
  if(flags & TCL_TRACE_READS) {
    /* n2 empty is a read of the array as a whole -- `info exists arr` on an
     * undefined traced array does exactly that. Nothing to resolve. */
    if(!n2 || !n2[0]) return NULL;
    idx = get_raw_index_in(nd_view.raw, n2, NULL);
    if(idx < 0 || idx >= nd_view.raw->nvars) return NULL;  /* stays unset: the read errors */
    /* RECORD ONLY WHAT THIS READ CREATED. The trace fires on every read, existing
     * element included (measured -- see the header comment), so recording
     * unconditionally appended one strdup'd key per read: unbounded growth on the
     * path every redraw of an annotated schematic walks. A key already in the
     * array is either already ours, or a script's own write about to be
     * overwritten; either way the list must not grow. Tcl suppresses this
     * variable's traces while this callback runs, so the Tcl_GetVar2 probe cannot
     * re-enter. */
    if(!Tcl_GetVar2(interp, "ngspice::ngspice_data", n2, TCL_GLOBAL_ONLY)) {
      nd_view_set(n2, idx);
      nd_view_record_key(n2);
    } else {
      nd_view_set(n2, idx);        /* re-resolve in place; the key is already known */
    }
  }
  return NULL;
}

/* THE ONE PUBLISH CALL. Both C publishers -- update_op() below and
 * backannotate_cursor_b_in_db() (callback.c) -- fill raw->cursor_b_val[] and
 * then call this instead of looping Tcl_SetVar2 over nvars.
 *
 * `prec` is the significant-digit count that publisher used to print with, so
 * the strings a script reads are byte-identical to the eager array's: 4 for
 * update_op()'s "%.4g", xctx->ev_precision for the cursor-B publisher.
 *
 * The unset is not tidiness: it is what removes any previous trace, so the
 * Tcl_TraceVar2 below cannot stack a second copy of the callback. */
void ngspice_data_arm(Raw *raw, int prec)
{
  /* unreachable from either publisher (both already require a Raw with values);
   * the guard is here so the sentinel write below can never be the crash. */
  if(!raw) return;
  Tcl_UnsetVar(interp, "ngspice::ngspice_data", TCL_GLOBAL_ONLY);
  nd_view_reset();                  /* belt and braces: the unset trace did this */
  nd_view.raw = raw;
  nd_view.prec = prec;
  Tcl_TraceVar2(interp, "ngspice::ngspice_data", NULL,
                TCL_GLOBAL_ONLY | TCL_TRACE_READS | TCL_TRACE_ARRAY | TCL_TRACE_UNSETS,
                ngspice_data_trace, NULL);
  /* The sentinels stay REAL elements: they are what makes `info exists
   * ngspice::ngspice_data` (actions.c) answer 1, and the key spellings are
   * byte-for-byte the ones the eager publishers wrote -- a LITERAL BACKSLASH
   * before the space.
   *
   * WHICH IS NOT WHAT `$arr(n\ vars)` READS, and an earlier revision of this
   * comment said it was. Tcl performs backslash substitution on an array index,
   * so that source form asks for the key `n vars` and errors with "no such
   * element"; a script must double the backslash (`$arr(n\\ vars)`, or
   * `set arr("n\\ vars")` through a variable). The spelling is pre-existing --
   * both eager publishers wrote the same literal, and src/ngspice_backannotate.tcl
   * (the pure-Tcl publisher) writes the PLAIN `n vars` instead, so the two do not
   * agree. Preserved byte-for-byte rather than fixed: changing it here would move
   * rows for a reason that has nothing to do with case mode. */
  Tcl_SetVar2(interp, "ngspice::ngspice_data", "n\\ vars", my_itoa(raw->nvars), TCL_GLOBAL_ONLY);
  Tcl_SetVar2(interp, "ngspice::ngspice_data", "n\\ points", "1", TCL_GLOBAL_ONLY);
}

/* ===========================================================================
 * MODE RESOLUTION -- four sources, in order (casemode batch item 3)
 * DECISIONS.md B2a/B2b, doc/claude/specs/raw_case_mode.md section 10.
 * ===========================================================================
 * explicit user setting -> `Option: casemode=` header -> schematic-name
 * comparison -> capital sniff (off by default). None of them answering is
 * "unknown", never "fold": B2b, and permanent, because the upstream patch that
 * would make the header appear by default is written and has not been sent.
 *
 * This resolves the mode of a FILE. It is REPORTING: nothing here touches
 * Raw.case_sensitive, which has its own verb (`xschem raw case`) and its own
 * re-read contract (spec section 3). The mode REQUESTED for a run lives on the
 * simulator profile (item 6), with sim_case_mode_floor() underneath it.
 */

/* One parser for the four mode words, so the verb, the header and the floor
 * cannot disagree about what a word means. Exact and lowercase, matching
 * raw_case_mode_parse() above; callers that must be liberal (the header value)
 * fold their own copy first. */
int raw_case_word_parse(const char *word)
{
  if(!word || !word[0]) return -1;
  if(!strcmp(word, "unknown")) return RAW_CASE_UNKNOWN;
  if(!strcmp(word, "fold")) return RAW_CASE_FOLD;
  if(!strcmp(word, "preserve")) return RAW_CASE_PRESERVE;
  if(!strcmp(word, "distinguish")) return RAW_CASE_DISTINGUISH;
  /* NOT "upper": see the RAW_CASE_UPPER comment in xschem.h */
  return -1;
}

const char *raw_case_mode_word(int mode)
{
  switch(mode) {
    case RAW_CASE_FOLD:        return "fold";
    case RAW_CASE_PRESERVE:    return "preserve";
    case RAW_CASE_DISTINGUISH: return "distinguish";
    case RAW_CASE_UPPER:       return "upper";
    default:                   return "unknown";
  }
}

const char *raw_case_source_word(int src)
{
  switch(src) {
    case RAW_CASE_SRC_EXPLICIT:  return "explicit";
    case RAW_CASE_SRC_HEADER:    return "header";
    case RAW_CASE_SRC_SCHEMATIC: return "schematic";
    case RAW_CASE_SRC_SNIFF:     return "sniff";
    default:                     return "none";
  }
}

/* Copy s[0..len) into dst, trimming ASCII blanks and CR/LF from both ends.
 * Returns 0 (and leaves dst empty) if the trimmed text does not fit, so an
 * over-long key can never be truncated INTO a match. */
static int raw_hdr_trim(char *dst, size_t dstsize, const char *s, size_t len)
{
  size_t a = 0, b = len;
  dst[0] = '\0';
  while(a < b && (s[a] == ' ' || s[a] == '\t')) ++a;
  while(b > a && (s[b-1] == ' ' || s[b-1] == '\t' || s[b-1] == '\n' || s[b-1] == '\r')) --b;
  if(b - a >= dstsize) return 0;
  memcpy(dst, s + a, b - a);
  dst[b - a] = '\0';
  return 1;
}

/* THE HEADER SOURCE. Three rules, each measured, each an injection defence:
 *
 * 1. ANCHORED at the start of the line, on `Option:`. `Title:` is the deck's
 *    own first line and it is USER TEXT -- the upstream repro's own title reads
 *    "* writes an ascii raw, so finding 1's header experiments can splice a
 *    line in". A deck titled `* casemode=distinguish` must not set the mode,
 *    and a deck titled `Option: casemode=distinguish` still arrives as
 *    `Title: Option: ...`, so the anchor holds against both.
 * 2. The KEY IS MATCHED EXACTLY, not case-insensitively. ngspice's variable
 *    names are case-SENSITIVE: measured 2026-08-16 on build-ver_50,
 *    `-D CaseMode=distinguish` and `-D CASEMODE=distinguish` both leave
 *    $curcasemode at `fold`, silently (upstream FINDINGS section 6 -- a
 *    misspelled variable NAME is a no-op). So `Option: CaseMode=preserve`
 *    records some other variable, and reading it as the case mode would claim a
 *    mode for a file whose mode was never set. Fixtures hdr_optname_upper.raw /
 *    hdr_optname_mixed.raw are exactly that shape and are REFUSED.
 * 3. The VALUE is matched case-insensitively, because ngspice's own value
 *    compare is: measured on the same build, `-D casemode=PRESERVE` and
 *    `-D casemode=Preserve` both give $curcasemode == preserve. Fixtures
 *    hdr_optval_upper.raw / hdr_optval_mixed.raw are ACCEPTED.
 *
 * Only the `Option:` key is read. A `Casemode:` key is refused even though it
 * is the obvious spelling: ngspice's own reader ABORTS THE LOAD on it ("Error:
 * strange line in rawfile", measured on 46 and on ver_50, upstream FINDINGS
 * section 1), so no writer can be emitting it and accepting it would only widen
 * the surface. `Command: set casemode=preserve` is refused for the same reason
 * -- `Command:` is a free-text provenance line, never parsed here.
 *
 * Returns -1 for "not an Option: casemode line", which is the overwhelmingly
 * common case, so the caller can tell "no verdict" from RAW_CASE_UNKNOWN. */
int raw_header_case_mode(const char *line)
{
  const char *eq;
  char key[64], val[64];

  if(!line) return -1;
  if(strncmp(line, "Option:", 7)) return -1;
  eq = strchr(line + 7, '=');
  if(!eq) return -1;
  /* split on the FIRST `=` and trim both halves -- upstream keeps the trim
   * because a foreign Option: value beginning `,`, `<=` or `>=` is re-emitted
   * with spaces around the `=`. A casemode value never can be, but the parse
   * is shared with whatever else lands on an Option: line. */
  if(!raw_hdr_trim(key, sizeof(key), line + 7, (size_t)(eq - (line + 7)))) return -1;
  if(strcmp(key, "casemode")) return -1;
  if(!raw_hdr_trim(val, sizeof(val), eq + 1, strlen(eq + 1))) return -1;
  strtolower(val);
  return raw_case_word_parse(val);
}

/* SOURCE 3, THE SCHEMATIC COMPARISON -- helpers.
 *
 * The candidate set from the raw side is deliberately narrow, and every
 * exclusion is one of the limits DECISIONS.md B2a records:
 *   - only `v(<node>)`, so device currents (`i(Vs)`, `i(@R.X1.Rq[i])`) and the
 *     sweep axis (`time`, `frequency`) are out;
 *   - <node> must be a plain identifier, so hierarchy-prefixed names
 *     (`v(x1.midnode)`, Xyce's `v(x1:midnode)`) and simulator-constructed ones
 *     (`v(v-sweep)`, the .dc scale) are out. Those are not names the schematic
 *     owns, and comparing them to a top-level net name is meaningless. */
static int raw_v_node(const char *name, char *out, size_t outsize)
{
  size_t n, i;
  if(!name) return 0;
  if(!(name[0] == 'v' || name[0] == 'V') || name[1] != '(') return 0;
  n = strlen(name);
  if(n < 4 || name[n-1] != ')') return 0;
  n -= 3;                                  /* the text between "v(" and ")" */
  if(n >= outsize) return 0;
  for(i = 0; i < n; ++i) {
    int c = (unsigned char)name[2 + i];
    if(!isalnum(c) && c != '_' && c != '$') return 0;
    out[i] = (char)c;
  }
  out[n] = '\0';
  return 1;
}

/* The schematic's own spelling of `node`, or "" when the schematic does not own
 * that name. NAMES THE SCHEMATIC OWNS = the `lab=` attribute of an instance or
 * of a wire, which is where a person writes a net name; `#`-prefixed names are
 * the netlister's inventions and are skipped.
 *
 * Deliberately NOT xctx->node_table: reaching it means calling
 * prepare_netlist_structs(), which is not a read-only query (it runs
 * free_simdata(), delete_netlist_structs() and a statusmsg), and its tokens
 * include propagated and auto-generated names as well as drawn ones. A
 * heuristic ranked THIRD may not have side effects.
 *
 * get_tok_value() returns a pointer into one static buffer that the next call
 * overwrites, hence the copy.
 *
 * EXACT SPELLING FIRST, then a UNIQUE case-insensitive one, and AMBIGUOUS when
 * there are two of those. Taking the FIRST case-insensitive hit was a real
 * defect, found by two independent reviewers of item 3 and fixed here: in a
 * case-DISTINGUISHING design -- the exact design a case-capable simulator
 * exists for -- `EN` and `en` are two different nets, and attributing the raw's
 * `en` to the schematic's `EN` scored a confident `fold` vote for a file that
 * had preserved every name. It gave the identical verdict for the folded and
 * the case-kept file, and the answer flipped when the two labels were merely
 * REORDERED in the .sch. Exactness settles it where the design itself is
 * unambiguous; where it is not, nothing may vote.
 *
 * Returns SCH_NAME_NONE      -- the schematic does not own that name;
 *         SCH_NAME_OWNED     -- it does, and `out` carries its spelling;
 *         SCH_NAME_AMBIGUOUS -- it owns two or more DIFFERENT spellings that
 *           fold to the same key and none of them is the raw's, so no spelling
 *           can speak for it: the caller skips the name entirely, exactly as it
 *           already skips an all-CAPITALS name the raw kept. */
#define SCH_NAME_NONE      0
#define SCH_NAME_OWNED     1
#define SCH_NAME_AMBIGUOUS 2
#define SCH_NAME_EXACT     3   /* internal: an exact hit, which nothing can beat */

static void sch_owned_consider(const char *lab, const char *node,
                               char *out, size_t outsize, int *state)
{
  if(!lab || !lab[0] || lab[0] == '#') return;
  if(!strcmp(lab, node)) {                 /* the schematic spells it exactly so */
    my_strncpy(out, lab, outsize);
    *state = SCH_NAME_EXACT;
    return;
  }
  if(my_strcasecmp(lab, node)) return;     /* not this net at all */
  if(*state == SCH_NAME_NONE) {
    my_strncpy(out, lab, outsize);
    *state = SCH_NAME_OWNED;
  } else if(*state == SCH_NAME_OWNED && strcmp(lab, out)) {
    *state = SCH_NAME_AMBIGUOUS;           /* two spellings, one folded key */
  }
}

static int sch_owned_name(const char *node, char *out, size_t outsize)
{
  int i, state = SCH_NAME_NONE;
  out[0] = '\0';
  if(!xctx) return SCH_NAME_NONE;
  for(i = 0; i < xctx->instances; ++i) {
    sch_owned_consider(get_tok_value(xctx->inst[i].prop_ptr, "lab", 0),
                       node, out, outsize, &state);
    if(state == SCH_NAME_EXACT) break;
  }
  if(state != SCH_NAME_EXACT) for(i = 0; i < xctx->wires; ++i) {
    sch_owned_consider(get_tok_value(xctx->wire[i].prop_ptr, "lab", 0),
                       node, out, outsize, &state);
    if(state == SCH_NAME_EXACT) break;
  }
  if(state == SCH_NAME_EXACT) return SCH_NAME_OWNED;
  if(state == SCH_NAME_AMBIGUOUS) out[0] = '\0';
  return state;
}

static int str_has_upper(const char *s)
{
  for(; *s; ++s) if(isupper((unsigned char)*s)) return 1;
  return 0;
}

/* SOURCE 3. Compare the raw's node names against the schematic's own spelling
 * of the same nets and report what the writer did to them. This is strictly
 * better than the capital sniff it replaces, because it has a reference point:
 * a net drawn `MidNode` arriving as `V(MIDNODE)` is neither `fold` nor
 * `preserve`, and the sniff calls it `preserve` and is wrong.
 *
 * Its limits are the ones B2a records, implemented rather than merely
 * documented:
 *   - it needs a schematic, and the File->Open-raw path may have none: no
 *     candidates then, and the answer is unknown;
 *   - an all-lowercase design gives no signal at all, so a schematic name with
 *     no capital in it is not counted -- `fold` and `preserve` produce the same
 *     bytes for it;
 *   - an all-CAPITALS schematic name (`EN`, `VDD`) is not counted when the raw
 *     kept it, because `preserve` and `upper` are then indistinguishable; the
 *     folded spelling of one still is, and still votes;
 *   - it cannot separate `preserve` from `distinguish` (both keep capitals), so
 *     case-kept reads as `preserve`, the safe reading;
 *   - a design that legitimately owns two nets differing only in case cannot be
 *     read at all: sch_owned_name() reports such a name AMBIGUOUS and it does
 *     not vote (a fold run over such a design is genuinely undecidable);
 *   - and it wants MOST OF THEM TO AGREE, not a single hit: at least two
 *     comparable names and a strict majority, so one coincidence decides
 *     nothing and a tie is unknown.
 *
 * AND IT ONLY SPEAKS FOR ITS OWN SCHEMATIC. The Raw records the schematic it
 * was read against (raw->schname / raw->level, stamped by raw_read(),
 * table_read() and extra_rawfile()), and `xschem load` does NOT clear a loaded
 * database -- so without this gate, opening an unrelated design flipped an
 * untouched file from an honest `unknown` to a confident and wrong `fold`
 * (item 3 fix round). A comparison against a schematic the file has nothing to
 * do with is not weak evidence, it is no evidence. */
int raw_case_mode_schematic(Raw *raw)
{
  int i, r, comparable = 0, fold = 0, preserve = 0, upper = 0, best, mode;
  char node[512], sname[512], folded[512], upped[512];

  if(!raw || !raw->names || !xctx) return RAW_CASE_UNKNOWN;
  if(raw->level < 0 || !raw->schname ||
     !xctx->sch[xctx->currsch] || strcmp(raw->schname, xctx->sch[xctx->currsch])) {
    /* NOT THE RAW'S OWN SCHEMATIC. Two very different reasons land here, and
     * conflating them made this source go silent one level down -- casemode
     * item 4 fix round, spec section 11.
     *
     * DESCENDED INSIDE THE RAW'S OWN HIERARCHY. raw->schname is still what sits
     * at raw->level of the current stack, so the file does belong to this
     * design; what changed is only WHICH level's objects xctx holds. Recompute
     * we cannot -- sch_owned_name() would compare the raw's top-level names
     * against the child's labels, which is a coincidence test, not evidence --
     * so the verdict reached at the raw's own level is REPLAYED. It was primed
     * at read time, so descending immediately after a read still has it. */
    if(raw->level >= 0 && raw->level <= xctx->currsch && raw->schname &&
       xctx->sch[raw->level] && !strcmp(raw->schname, xctx->sch[raw->level])) {
      dbg(1, "raw_case_mode_schematic(): descended to %s inside %s -> cached %s\n",
          xctx->sch[xctx->currsch] ? xctx->sch[xctx->currsch] : "<NULL>",
          raw->schname, raw_case_mode_word(raw->sch_case_mode));
      return raw->sch_case_mode;
    }
    /* AN UNRELATED DESIGN. Item 3's rule stands untouched: `xschem load` does
     * not clear a loaded database, and a comparison against a schematic the
     * file has nothing to do with is not weak evidence, it is no evidence. */
    dbg(1, "raw_case_mode_schematic(): raw belongs to %s, current is %s -> unknown\n",
        raw->schname ? raw->schname : "<NULL>",
        xctx->sch[xctx->currsch] ? xctx->sch[xctx->currsch] : "<NULL>");
    return RAW_CASE_UNKNOWN;
  }
  for(i = 0; i < raw->nvars; ++i) {
    if(!raw->names[i]) continue;
    if(!raw_v_node(raw->names[i], node, sizeof(node))) continue;
    r = sch_owned_name(node, sname, sizeof(sname));
    if(r != SCH_NAME_OWNED) continue;          /* not owned, or owned twice over */
    if(!sname[0]) continue;
    if(!str_has_upper(sname)) continue;        /* no case signal in this name */
    my_strncpy(folded, sname, sizeof(folded));
    strtolower(folded);
    my_strncpy(upped, sname, sizeof(upped));
    strtoupper(upped);
    if(!strcmp(node, sname) && !strcmp(node, upped)) continue; /* ambiguous */
    ++comparable;
    if(!strcmp(node, sname)) ++preserve;
    else if(!strcmp(node, folded)) ++fold;
    else if(!strcmp(node, upped)) ++upper;
    /* else: some other casing entirely -- it counts against a clean answer
     * (it is in `comparable`) and votes for nothing */
  }
  /* Every exit below is a verdict computed against the RIGHT schematic, so each
   * one is stamped -- including an honest `unknown`, which must be able to
   * overwrite a stale answer when names[] changes under a raw_add_vector(). */
  if(comparable < 2) return (raw->sch_case_mode = RAW_CASE_UNKNOWN);
  best = fold; mode = RAW_CASE_FOLD;
  if(preserve > best) { best = preserve; mode = RAW_CASE_PRESERVE; }
  if(upper > best)    { best = upper;    mode = RAW_CASE_UPPER; }
  /* no majority, or a tie */
  if(2 * best <= comparable) return (raw->sch_case_mode = RAW_CASE_UNKNOWN);
  dbg(1, "raw_case_mode_schematic(): %d comparable, fold=%d preserve=%d upper=%d -> %s\n",
      comparable, fold, preserve, upper, raw_case_mode_word(mode));
  return (raw->sch_case_mode = mode);
}

/* SOURCE 4, THE CAPITAL SNIFF. Last resort, off unless the Tcl variable
 * `raw_case_sniff` is set, and it can only ever answer `preserve`.
 *
 * "No capitals" is NOT evidence of `fold`: an all-lowercase design under
 * `preserve` writes exactly the same file. And a capital is weak evidence the
 * other way too -- upstream RESPONSE.md section 4 records that a `fold` run
 * hands back the DECK's spelling when the deck names the vector, so
 * `write f.raw v(In)` under fold labels the column `v(In)`. That is why this
 * source is ranked last and defaults off, and why the schematic comparison
 * above exists at all. */
int raw_case_mode_sniff(Raw *raw)
{
  int i;
  if(!raw || !raw->names) return RAW_CASE_UNKNOWN;
  for(i = 0; i < raw->nvars; ++i) {
    if(raw->names[i] && str_has_upper(raw->names[i])) return RAW_CASE_PRESERVE;
  }
  return RAW_CASE_UNKNOWN;
}

int raw_resolve_case_mode(Raw *raw, int *source)
{
  int mode;
  if(source) *source = RAW_CASE_SRC_NONE;
  if(!raw) return RAW_CASE_UNKNOWN;
  if(raw->explicit_case_mode != RAW_CASE_UNKNOWN) {
    if(source) *source = RAW_CASE_SRC_EXPLICIT;
    return raw->explicit_case_mode;
  }
  if(raw->hdr_case_mode != RAW_CASE_UNKNOWN) {
    if(source) *source = RAW_CASE_SRC_HEADER;
    return raw->hdr_case_mode;
  }
  mode = raw_case_mode_schematic(raw);
  if(mode != RAW_CASE_UNKNOWN) {
    if(source) *source = RAW_CASE_SRC_SCHEMATIC;
    return mode;
  }
  if(tclgetboolvar("raw_case_sniff")) {
    mode = raw_case_mode_sniff(raw);
    if(mode != RAW_CASE_UNKNOWN) {
      if(source) *source = RAW_CASE_SRC_SNIFF;
      return mode;
    }
  }
  return RAW_CASE_UNKNOWN;   /* B2b: unknown, and NOT fold */
}

int sim_case_mode_floor(void)
{
  int mode = raw_case_word_parse(tclgetvar("sim_case_mode"));
  if(mode <= RAW_CASE_UNKNOWN) return RAW_CASE_FOLD;
  return mode;
}

/* THE MODE THE DECK WE ARE WRITING WILL BE RUN IN -- casemode item 14.
 * doc/claude/specs/raw_case_mode.md section 14, DECISIONS.md C2 and B1.
 *
 * A netlist is a question about a RUN, and about a run that has not happened
 * yet, so none of the four file sources of raw_resolve_case_mode() can answer
 * it: they read the bytes of a file some simulator already wrote. What answers
 * it is the REQUESTED mode -- the per-profile mode, with the global floor
 * underneath it. This wrapper is the ONE place that layering lives, and it keeps
 * the netlister's question ("what will run this deck?") separate from the
 * resolver's ("what wrote this file?").
 *
 * (This paragraph read "today the global floor, from item 6 onwards the
 * per-profile mode" until issue 0506 took the layering point below. Item 6
 * deliberately did not, and section 10 records why.)
 *
 * The floor asserting `fold` without evidence is legitimate HERE and is stated,
 * not inherited: section 10 bars the floor from a FILE's verdict, and item 4
 * recorded the same distinction for the cross-probe senders -- a question about
 * a run may use it. C2 spells out the direction: assume `fold` when no profile
 * is set, because that is what a stock `apt` ngspice does (A1).
 *
 * NOT consulted: xctx->raw. A database loaded in the viewer describes a run
 * that already happened, possibly of another design, and its mode is a
 * statement about those bytes -- letting it steer the deck we are about to
 * write would be the reverse of item 4's "bytes beat the flag" rule, since here
 * there are no relevant bytes at all yet. */
int netlist_case_mode(void)
{
  int mode;
  /* ISSUE 0506 -- the layering point above is now taken. `simulator_profiles.md`
   * section 10 left this wrapper returning the floor and said, in as many words,
   * that this is the expression that goes in it "when a consumer needs it". The
   * consumer arrived: once `proc simulate` composes the run from the profile,
   * a netlister still asserting the global floor would be describing a different
   * run from the one about to happen -- and under a `distinguish` profile that is
   * not cosmetic, because C2's collision warning is silent under `distinguish`
   * and loud under `fold`, so the wrong source makes it fire on a design where
   * the two spellings really are two nodes.
   *
   * SPICE ONLY, and that disposes of section 10's second caveat by construction
   * rather than by handling it: `netlist_type` is not always a `sim()` tool name,
   * so we ask only for the one type whose tool name is known -- and it is also
   * the only netlist type for which the question means anything at all. Every
   * other type keeps the floor, i.e. the pre-0506 answer.
   *
   * ZERO CHANGE FOR THE SHIPPED STATE. No default row carries a `casemode`, so
   * `sim_profile_casemode` falls through to `sim_case_mode` -- the same variable
   * `sim_case_mode_floor()` reads -- and the two answers are identical until a
   * user sets a per-profile mode in item 13's dialog. */
  if(!xctx || xctx->netlist_type != CAD_SPICE_NETLIST) return sim_case_mode_floor();
  tcleval("sim_netlist_casemode spice");
  mode = raw_case_word_parse(tclresult());
  if(mode <= RAW_CASE_UNKNOWN) return sim_case_mode_floor();
  return mode;
}

/* GIVE THE Tcl SIDE THE CHANCE TO MERGE THE BLANKET OPERATING-POINT DUMP THAT
 * BELONGS TO THE DATABASE ABOUT TO BE PUBLISHED (issue 1364).
 *
 * ⚠ WHY A HOOK AND NOT A READER. The sidecar ngspice's `set altshow` + `show
 * all >` writes is only HALF a database: the node voltages come from the deck's
 * own `.save all` and carry no hierarchy knowledge, so a reader that BUILT
 * xctx->raw from the dump would throw them away. It is merged in through
 * `xschem raw add`, which is Tcl, which is where op_annot.tcl's parser already
 * lives -- and re-implementing that parser in C to avoid one tcleval() would be
 * two parsers for one grammar.
 *
 * ⚠ WHY HERE. update_op() is this tree's own choke point for "annotate the
 * operating point" -- the D5-3 comment below has said so since it was written,
 * and `raw select` joined the three callers it names. Wiring the doors one at a
 * time is what issue 1364 IS: issue 1333 wired `op_annot::db_attach` and left
 * `xschem annotate_op` -- the verb 61 committed schematics, both Annotate
 * Operating Point menu items and every carried-across raw go through -- with no
 * merge at all.
 *
 * ⚠ THE RE-ENTRY GUARD IS LOAD-BEARING, NOT BELT. op_annot::opdump_read ends
 * with `xschem update_op` (its own comment explains why: without that republish
 * the accessors read zeros), which lands straight back here. `busy` is what
 * makes the merge run once and the publish run twice, instead of recursing.
 *
 * ⚠ AND IT MUST NOT RAISE INTO THE PUBLISHER. The script tests for the proc
 * before calling it (a session that never sourced op_annot.tcl is not an error)
 * and catches it (a sidecar that will not parse must not turn a good attach into
 * a refusal -- the raw's node half is still good). The result is reset so this
 * hook cannot be mistaken for the command's own answer. */
static void op_annot_autofill(void)
{
  static int busy = 0;
  if(busy) return;
  busy = 1;
  tcleval("if {[info procs ::op_annot::opdump_autofill] ne {}}"
          " {catch {::op_annot::opdump_autofill}}");
  Tcl_ResetResult(interp);
  busy = 0;
}

int update_op()
{
  int res = 0, p = 0, i;
  Tcl_UnsetVar(interp, "ngspice::ngspice_data", TCL_GLOBAL_ONLY);
  /* S9 / invariant I3: the OP-annotation overlay caches one rendered block per
   * instance and flushes it on an observed-state epoch. Re-running the SAME deck
   * and re-annotating republishes into the SAME Raw allocation with identical
   * nvars/level and annot_p 0 -> 0, so nothing observable moves and the overlay
   * would keep showing THE PREVIOUS RUN'S NUMBERS. This is the explicit bump.
   * It is placed before the digital refusal below on purpose: "nothing was
   * published" invalidates the cache exactly as a new point does. */
  annot_data_changed();
  /* RULING D5-3, enforcement point 1 of 3 -- THE POINT-0 PUBLISHER.
   * This is the choke point every "annotate the operating point" request funnels
   * through: the `annotate_op` arm, both `raw switch` gates and the bare
   * `xschem update_op` verb. A digital database publishes NOTHING, and the
   * Tcl array stays UNSET (cleared above) rather than keeping the previous
   * database's numbers -- a stale voltage on the schematic is the one outcome
   * worse than no voltage. Answers 0, i.e. "nothing was published", which is
   * what `xschem update_op` reports to the script that asked. */
  if(raw_is_digital(xctx->raw)) {
    backannot_refuse_digital(xctx->raw->rawfile);
    return 0;
  }
  /* ISSUE 0836, enforcement point 1 of 1 -- A ZERO-POINT DATABASE PUBLISHES
   * NOTHING, and unguarded it SIGSEGVs rather than merely publishing nothing.
   *
   * THE MECHANISM: read_raw_data_block() sizes every column with
   *   my_realloc(_ALLOC_ID_, &raw->values[p], (offset + npoints) * sizeof(SPICE_DATA))
   * (save.c, the loop just below the values[] calloc), and my_realloc() with a
   * size of 0 FREES AND NULLS (util.c). So with npoints == 0 and offset == 0
   * `raw->values` is non-NULL while every `raw->values[v]` is NULL, and
   * read_dataset() still returns 1. The gate below tests the OUTER array and
   * then dereferences the INNER one, with `p` pinned at 0 -- a NULL[0] read.
   *
   * WHY IT IS THE ORDINARY PATH: see backannot_refuse_empty() above. ngspice
   * writes `No. Points: 0` at the start of a run and backfills it at the end,
   * so every simulation leaves a well-formed zero-point raw on disk for its
   * whole duration. Three shipped verbs reach this with one, measured
   * 2026-08-26: `xschem update_op` after `xschem raw read <f> op 999 1000`
   * (a sweep window that excludes every point), `xschem annotate_op <live raw>`,
   * and `xschem raw switch <n>` -- the last because scheduler.c snapshots
   * `Raw *raw = xctx->raw` BEFORE the switch and then gates update_op() on the
   * OUTGOING database's allpoints while update_op() reads the INCOMING one.
   *
   * WHICH FIELD, AND WHAT THE OTHER ONE ANSWERED. Guarded on `allpoints`,
   * a plain int that cannot be indexed wrong. Issue 0836 suggested
   * `npoints[raw->datasets] > 0` instead; that is an OUT-OF-BOUNDS READ.
   * Measured on both fixtures: `datasets` is 1 by the time update_op() runs
   * (read_dataset() does raw->datasets++ AFTER read_raw_data_block()), while
   * the npoints array was realloc'd to `datasets+1` entries BEFORE that
   * increment and therefore holds exactly ONE. So npoints[datasets] is
   * npoints[1], one past the live entry; npoints[0] answers 0 correctly and
   * allpoints answers 0 correctly. allpoints is also the field every other
   * point-count guard in the tree already uses (draw.c's `point >= allpoints`,
   * callback.c's `allpoints > 1`), and it is set on all four reader paths
   * (raw_read, table_read, vcd_read, new_rawfile).
   *
   * SHAPE: the D5-3 refusal above, not a second idiom -- refuse, say why once,
   * `return 0` meaning "nothing was published", and leave whatever was
   * previously attached alone rather than half-publishing (invariant I3).
   *
   * ⚠ IT MUST RETURN BEFORE `annot_p = 0` BELOW, not after. `annot_p >= 0` is
   * the term every published-annotation gate in the tree is built on: the
   * live_cursor2 readers in token.c, spice_get_node() in the same file, the
   * `xschem raw value <node> -1` arm of scheduler.c, and op_annot.tcl. A guard
   * that let annot_p reach 0 would make every one of them read the
   * my_calloc-zeroed cursor_b_val and print 0 V on the schematic instead of
   * blanking -- a fabricated number, which is the exact outcome RULING D5-1
   * exists to prevent.
   *
   * ⚠ THAT INVENTORY WAS ONCE SHORTER THAN THE TRUTH -- ISSUE 0861, NOW
   * FIXED, AND THE LESSON IS THE PART THAT STILL MATTERS. An earlier revision
   * of this comment listed only the live_cursor2 readers and op_annot.tcl, and
   * two readers of cursor_b_val carried no annot_p term at all: token.c's
   * spice_get_node(), which renders a @spice_get_node text on a schematic, and
   * the cursor fall-through of scheduler.c's `raw value` verb. Both tested only
   * that the vector index resolved, so a probe symbol -- or the shipped
   * devices/scope_ammeter.sym -- printed the calloc zero WHENEVER nothing had
   * been published. Measured 2026-08-27: the same three data points rendered
   * `-` with nothing loaded, `0` as a refused transient, and the true `1.8` as
   * an operating point; on the ammeter that read as a confident zero amps
   * through the branch. The audit that produced the old count stopped at
   * op_annot.tcl's _annotated and never reached the C renderers. Both are
   * guarded now, and tests/headless/test_spice_get_node_0861.tcl pins them --
   * including a structural row over THIS comment, because no behaviour can see
   * a comment go false. Adding a reader of cursor_b_val obliges you to add the
   * annot_p term to it and to this list, in the same commit.
   *
   * ⚠ NOT COVERED HERE: this guard is update_op()-local by ruling (the
   * narrow option of 0836's open question). The other zero-point dereferences
   * on the same database are fixed SEPARATELY and elsewhere -- get_raw_value()
   * now bounds `point` from below and raw_get_pos() refuses an empty dataset
   * (issue 0852, which also covers waves_callback()'s identical shape). Do not
   * read THIS guard as closing them, and do not read their fix as closing this
   * one: three call sites, three guards, one input. Still open on the same
   * input: `xschem raw switch` gates the republish on the OUTGOING database's
   * point count (issue 0853), which this guard catches one frame late. */
  if(xctx->raw && xctx->raw->allpoints <= 0) {
    backannot_refuse_empty(xctx->raw->rawfile);
    return 0;
  }
  /* ISSUE 0856 -- A TRANSIENT DOES NOT PUBLISH AN OPERATING POINT.
   * (An earlier draft of this line claimed the stronger "ONLY AN OPERATING
   * POINT PUBLISHES AN OPERATING POINT". That is not yet true -- see the
   * ISSUE 0862 note below -- and a comment must not out-claim its code.)
   * RULED BY THE USER 2026-08-26: "We haven't yet built anything for annotating
   * from TRAN results, so it should do nothing silently."
   *
   * `p` is pinned at 0 twenty lines below and there was NO sim_type test here at
   * all, so a 5-point transient published values[i][0] -- t=0, the DC initial
   * condition -- as the operating point. Measured: v(a) 0,1,2,3,4 published 0.
   *
   * THIS IS THE CHOKE POINT, which is why the guard is here and not at the one
   * caller that was reported. FOUR routes reach this function with a non-op
   * database and this single guard answers all four identically: scheduler.c's
   * annotate_op transient fallback, the route the user actually hit; `xschem
   * annotate_op <f> <lvl> tran`, which names the type explicitly; `xschem raw
   * switch`, whose op/dc gate lives in the caller and which issue 0853 measured
   * asking the WRONG database; and the bare `xschem update_op` verb.
   *
   * ⚠ THE scheduler.c FALLBACK STAYS -- IT IS NOT DEAD CODE, AND AN EARLIER
   * DRAFT OF THIS COMMENT WRONGLY SAID IT HAD BEEN DELETED. Do not read "the
   * user ruled against annotating a transient" as "nothing should attach one".
   * That line is the ATTACH door for CURSOR-DRIVEN transient annotation, which
   * is a built and shipping feature (RULING D4, step S11) pinned by section T
   * of tests/headless/test_op_annot.tcl; deleting it takes ~20 rows down while
   * changing nothing whatever about this ruling. The transient still attaches,
   * and this guard refuses to publish its point 0 as an operating point. See
   * the matching comment at that line in scheduler.c.
   *
   * SILENT, DELIBERATELY, AND UNLIKE ITS TWO NEIGHBOURS. The digital (D5-3) and
   * zero-point (0836) refusals each mint a sentence because each describes a
   * database the user deliberately pointed at and deserves an explanation for.
   * This one is a policy the user asked not to dress up -- "why complicate
   * things?" -- and the explanation the user actually needs arrives one level
   * up, from the chord (issue 0857) which re-asks `xschem raw loaded` and
   * reports for itself. `return 0` still means "nothing was published", which is
   * what a calling script reads.
   *
   * ⚠ "SILENT" NAMES THE CHANNELS A PERSON LOOKS AT, and all three hold: no
   * CIW line, no status line, no number on the schematic. The dbg(0) below is
   * not one of them -- it reaches stderr and the action log, where someone
   * editing a schematic never sees it but a script grepping a log will, once
   * per call. dbg(0) is the level both neighbouring refusals in this function
   * already use, so it stays; demoting this one alone would be a second idiom
   * for no reader's benefit. Recorded, unratified, in issue 0860.
   *
   * `dc` IS ACCEPTED, and that is not slack: read_dataset() rewrites a
   * multi-point OP to `dc`, and Xyce spells its operating point as a 1-point DC
   * transfer characteristic. Both `raw switch` gates spell the same op/dc PAIR.
   * A NULL sim_type is refused -- nothing that cannot name itself gets to be an
   * operating point.
   *
   * ⚠ BUT THIS TEST IS ONE TERM WEAKER THAN THOSE TWO GATES -- ISSUE 0862.
   * scheduler.c's `raw switch` and `switch_back` both require `allpoints == 1`
   * as well as the op/dc pair; this guard tests the TYPE ONLY. So a genuine
   * multi-point .dc SWEEP still publishes its FIRST STEP as the operating
   * point. Measured 2026-08-27: a 5-point DC transfer characteristic answers
   * update_op() with 1, puts its v-sweep=0 step on the schematic, and even
   * declares "n points = 1" while holding 5. That is pre-existing -- this guard
   * did not change the dc path -- but it means the transient is refused while
   * the sweep is not, which is why the headline above was narrowed. Do NOT
   * "fix" it by bolting `allpoints == 1` on here: row T26 is a THREE-point
   * Operating Point that read_dataset() rewrote to `dc`, and it must keep
   * publishing. Point count alone does not separate the two; the sweep
   * variable does. Measure before choosing.
   *
   * ⚠ THE WIDENING (ISSUE 0860): THIS REFUSES EVERY sim_type THAT IS NOT
   * op/dc, NOT MERELY `tran`. The user ruled about transients; the test is
   * written as an ALLOW-LIST, so `ac`, `noise`, `table` and `vcd` are refused
   * by it too -- measured 2026-08-27, an ascii table database answers `xschem
   * update_op` with 0 and puts nothing on the schematic. That is deliberate,
   * and it is the NARROWER reading that would be unsafe: a denylist testing
   * only for `tran` leaves ac, noise and table publishing values[i][0] as an
   * operating point, which is a number that was never measured for the device
   * it is drawn beside -- precisely what RULING D5-1 forbids. Nothing but op/dc
   * has ever held a meaningful operating point. Row T27 of
   * tests/headless/test_op_annot.tcl pins the widening AS BEHAVIOUR, so a later
   * change of mind reds a test instead of passing unnoticed.
   *
   * ⚠ THIS GUARD SHADOWS THE D5-3 DIGITAL REFUSAL ABOVE. DO NOT REORDER THE
   * TWO (ISSUE 0859). "vcd" is the only sim_type raw_is_digital() answers true
   * for -- raw_reader_table above has exactly one digital entry -- and "vcd" is
   * neither "op" nor "dc", so THIS guard would refuse a digital database as
   * well, with the identical observable: return 0, the array left unset. The
   * refusal above is the ONLY place the user-facing "is a digital results
   * database" sentence is minted (RULING D5-4). Put this guard first and that
   * sentence is never spoken: someone who points Op Annotate at a .vcd gets
   * silence instead of an explanation, and NO behavioural row in the tree would
   * notice, because from Tcl the two refusals are indistinguishable. That is
   * why BA37 of tests/headless/test_backannotate_digital.tcl pins the ORDER.
   *
   * ⚠ BA37 GREPS THIS FUNCTION, AND THIS COMMENT QUOTES ITS TOKENS. It looks
   * for `raw_is_digital(`, `backannot_refuse_digital(` and this guard's own
   * `sim_type, "op")` -- all three appear in the prose here. It counts them on
   * CODE LINES ONLY, skipping every line whose first non-blank character is a
   * star or which opens a comment, so the quotations above are invisible to it
   * and only moving real code can change its answer. Keep any new prose in this
   * block in that shape, or BA37 starts counting sentences as calls. */
  /* ⚠ BOTH BRANCHES CHANGED THIS FUNCTION AND GIT MERGED THEM WITH NO CONFLICT
   * MARKER, which is the sharpest thing the `annotate` merge found. `annotate`
   * added the op/dc guard below; `fluid-editing` (item 5b, DECISIONS.md D3)
   * turned the publisher into ngspice_data_arm(), a read-traced LAZY VIEW that
   * resolves any name through get_raw_index_in(). Merged, the guard returns
   * before the arm, so a transient armed nothing and ~40 checks across
   * test_raw_case_mode, test_ngspice_data_view and test_ngspice_data_ctx went
   * red at once -- none of them with a conflict to point at.
   *
   * THE GUARD STAYS, AND HERE IS WHY IT IS NOT MERELY THE OLDER RULING. It was
   * tempting to move it to `annot_p` alone -- token.c gates the C overlay on
   * `annot_p >= 0`, so leaving annot_p at -1 stops the C road while the array
   * still resolves names for a script. MEASURED FALSE AS A SEPARATION: the
   * array is ALSO the schematic's value source on the Tcl road
   * (`ngspice::get_voltage` reads it, and test_backannotate_digital's own
   * annot_get calls that "what the SCHEMATIC would print"). Arming it for a
   * transient therefore puts t=0 on the schematic wearing the label
   * "operating point" -- which is exactly what the user ruled out, verbatim, on
   * 2026-08-26: *"We haven't yet built anything for annotating from TRAN
   * results, so it should do nothing silently."* One array, two consumers, and
   * no way to serve one without serving the other.
   *
   * WHAT THAT COSTS `fluid-editing`, said plainly: its case-mode ladder can no
   * longer be exercised through a TRANSIENT. It does not need to be -- the
   * ladder is about NAME SPELLING, which is the same in every analysis -- so
   * those suites now arm the view from an op/dc database and assert the same
   * rulings. Issue 1240 records the collision and the option that was NOT
   * taken (splitting the array into an annotation channel and a resolution
   * channel), because that is a design change and not a merge's business. */
  if(!xctx->raw || !xctx->raw->sim_type ||
     (strcmp(xctx->raw->sim_type, "op") && strcmp(xctx->raw->sim_type, "dc"))) {
    dbg(0, "update_op(): '%s' is not an operating point database, publishing nothing\n",
        (xctx->raw && xctx->raw->sim_type) ? xctx->raw->sim_type : "<none>");
    return 0;
  }
  /* ⚠ THE BLANKET DUMP IS MERGED HERE, BELOW EVERY REFUSAL AND ABOVE THE
   * PUBLISH (issue 1364). Below, so a digital, zero-point or non-op/dc
   * database is never merged into -- the three guards above have already
   * decided nothing is going to be published. Above, so the columns it adds are
   * in nvars by the time cursor_b_val[] is filled and ngspice_data_arm() takes
   * its view; run it after the loop and the very numbers it supplied would
   * publish one press late. See op_annot::opdump_autofill (src/op_annot.tcl)
   * for the gate it applies to itself, and rows W8..W15 of
   * tests/headless/test_op_dump_altshow.tcl for the fence. */
  op_annot_autofill();
  if(xctx->raw && xctx->raw->values) {
    xctx->raw->annot_p = 0;
    op_values_note(); /* issue 1962: a new run's values take the mark of the edits before them away */
    dbg(1, "update_op(): nvars=%d\n", xctx->raw->nvars);
    for(i = 0; i < xctx->raw->nvars; ++i) {
      res = 1;
      xctx->raw->cursor_b_val[i] =  xctx->raw->values[i][p];
      dbg(1, "%s = %g\n", xctx->raw->names[i], xctx->raw->values[i][p]);
    }
    /* casemode item 5b: no per-variable Tcl_SetVar2 any more. cursor_b_val[]
     * above IS the published data; ngspice_data_arm() makes the Tcl array a
     * read-traced view over it, resolved through get_raw_index_in(). `4` is
     * the "%.4g" this loop used to print with, kept so the strings a script
     * reads do not change. */
    ngspice_data_arm(xctx->raw, 4);
  }
  return res;
}

/* Read data organized as a table
 * First line is the header line containing variable names.
 * data is presented in column format after the header line
 * First column is sweep (x-axis) variable
 * Double empty lines start a new dataset
 * Single empty lines are ignored
 * Datasets can have different # of lines.
 * new dataset do not start with a header row.
 * Lines beginning with '#' are comments and ignored
 *
 *    time    var_a   var_b   var_c
 * # this is a comment, ignored
 *     0.0     0.0     1.8    0.3
 *   <single empty line: ignored>
 *     0.1     0.0     1.5    0.6
 *     ...     ...     ...    ...
 *   <empty line>
 *   <Second empty line: start new dataset>
 *     0.0     0.0     1.8    0.3
 *     0.1     0.0     1.5    0.6
 *     ...     ...     ...    ...
 *
 */
int table_read(const char *f)
{
  int res = 0;
  FILE *fd;
  int ufd;
  size_t lines, bytes;
  char *line = NULL, *line_ptr, *line_save;
  const char *line_tok;
  Raw *raw;
  if(xctx->raw) {
    dbg(0, "table_read(): must clear current data file before loading new\n");
    return 0;
  }
  /* quick inspect file and get upper bound of number of data lines */
  ufd = open(f, O_RDONLY);
  if(ufd < 0) goto err;
  count_lines_bytes(ufd, &lines, &bytes);
  close(ufd);

  xctx->raw = my_calloc(_ALLOC_ID_, 1, sizeof(Raw));
  raw = xctx->raw;
  raw->level = -1;
  raw->annot_p = -1;
  raw->annot_sweep_idx = -1;

  int_hash_init(&raw->table, HASHSIZE);
  fd = my_fopen(f, fopen_read_mode);
  if(fd) {
    int nline = 0;
    int field;
    int npoints = 0;
    int dataset_points = 0;
    int prev_prev_empty = 0, prev_empty = 0;
    res = 1;
    /* read data line by line */
    while((line = my_fgets(fd, NULL))) {
      int empty = 1;
      if(line[0] == '#') {
        goto clear;
      }
      line_ptr = line;
      while(*line_ptr) { /* non empty line ? */
        if(*line_ptr != ',' && *line_ptr != ' ' && *line_ptr != '\t' && *line_ptr != '\n') {
          empty = 0;
          break;
        }
        line_ptr++;
      }
      if(empty) {
        prev_prev_empty = prev_empty;
        prev_empty = 1;
        goto clear;
      }
      if(!raw->datasets || (prev_prev_empty == 1 && prev_empty == 1) ) {
        raw->datasets++;
        my_realloc(_ALLOC_ID_, &raw->npoints, raw->datasets * sizeof(int));
        dataset_points = 0;
      }
      prev_prev_empty = prev_empty = 0;
      line_ptr = line;
      field = 0;
      /*
       * #ifdef __unix__
       * while( (line_tok = strtok_r(line_ptr, ", \t\n", &line_save)) ) {
       * #else
       */
      while( (line_tok = my_strtok_r(line_ptr, ", \t\n", "\"", 0, &line_save)) ) {
      /*
       * #endif
       */
        line_ptr = NULL;
        /* dbg(1,"%s ", line_tok); */
        if(nline == 0) { /* header line */
          my_realloc(_ALLOC_ID_, &raw->names, (field + 1) * sizeof(char *));
          raw->names[field] = NULL;
          my_strcat(_ALLOC_ID_, &raw->names[field], line_tok);
          int_hash_lookup(&raw->table, raw->names[field], field, XINSERT_NOREPLACE);
          raw->nvars = field + 1;
        } else { /* data line */
          if(field >= raw->nvars) break;
          #if SPICE_DATA_TYPE == 1 /* float */
          raw->values[field][npoints] = (SPICE_DATA)my_atof(line_tok);
          #else /* double */
          raw->values[field][npoints] = (SPICE_DATA)my_atod(line_tok);
          #endif
        }
        ++field;
      }
      if(nline) { /* skip header line for npoints calculation*/
        ++npoints;
        dataset_points++;
      }
      raw->npoints[raw->datasets - 1] = dataset_points;
      /* dbg(1, "\n"); */
      ++nline;
      if(nline == 1) {
        int f;
        raw->values = my_calloc(_ALLOC_ID_, raw->nvars + 1, sizeof(SPICE_DATA *));
        for(f = 0; f <= raw->nvars; f++) { /* one extra column for wave expressions */
          my_realloc(_ALLOC_ID_, &raw->values[f], lines * sizeof(SPICE_DATA));
        }
      }
      clear:
      my_free(_ALLOC_ID_, &line);
    } /* while(line ....) */
    raw->allpoints = 0;
    if(res == 1) {
      int i;
      my_strdup2(_ALLOC_ID_, &raw->rawfile, f);
      my_strdup2(_ALLOC_ID_, &raw->schname, xctx->sch[xctx->currsch]);
      raw->level = xctx->currsch;
      raw_case_mode_schematic(raw);   /* prime source 3 -- see raw_read() */
      raw->allpoints = 0;
      for(i = 0; i < raw->datasets; ++i) {
        raw->allpoints +=  raw->npoints[i];
      }
      dbg(0, "Table file data read: %s\n", f);
      dbg(0, "points=%d, vars=%d, datasets=%d\n",
             raw->allpoints, raw->nvars, raw->datasets);
    } else {
      dbg(0, "table_read(): no useful data found\n");
    }
    raw->cursor_b_val = my_calloc(_ALLOC_ID_, raw->nvars, sizeof(double));
    fclose(fd);
    return res;
  }
  err:
  dbg(0, "table_read(): failed to open file %s for reading\n", f);
  /* A reader that answers 0 must leave xctx->raw exactly as it found it: NULL.
   * This label is reached with a HALF-BUILT Raw whenever the two opens above
   * disagree about the file -- the probe is a bare open(), which succeeds on a
   * directory and on /dev/null, while my_fopen() (src/util.c) rejects anything
   * that is not S_ISREG. The orphan left behind is INVISIBLE (raw->level is -1,
   * so sch_waves_loaded() and `xschem raw loaded` still answer -1) and the next
   * non-spice read adopts it into the registry and strcmp()s its NULL rawfile.
   * vcd_read() has had this exact line at its `done:` label since it was
   * written; table_read() was the odd one out among readers declared against
   * the same contract (src/xschem.h, on vcd_read()), which table_read() itself
   * enforces on ENTRY above and used to break on exit. One line kills both the
   * crash and the ~250 KB-per-attempt leak, because the orphan is what both are
   * made of. Issue 0306 part 1; checks S1-S5 in
   * tests/headless/test_raw_read_failure_0306.tcl.
   *
   * It belongs HERE and not on every `return 0`. The other `return 0` is the
   * ENTRY guard, which fires with an xctx->raw that belongs to SOMEONE ELSE and
   * with nothing of its own allocated yet; freeing there would destroy a live
   * database. That is a statement about what the guard means, not a measured
   * result: no shipped caller can reach it, because all four
   * read_rawfile_by_type() call sites NULL xctx->raw first (save.c's two read
   * arms assign it directly, the three scheduler.c verbs go through
   * extra_rawfile(3, ...)). So the placement is forward-looking and currently
   * unexercised -- the nearest measured relative is sabotage SAB-6, which moves
   * this free onto the SUCCESS path and kills the process a different way.
   *
   * The dbg() is the only externally visible trace that the orphan existed:
   * `xschem raw loaded` answers -1 either way, which is what makes the orphan
   * invisible in the first place. It fires ONLY when there is something to
   * discard, so a nonexistent path (which `goto err`s before the allocation)
   * stays silent -- checks C*f and C17 turn that difference into evidence that
   * this line runs, which no assertion about the ABSENCE of a crash can give.
   * no_warning=1 on the free: this dbg() has already said it, more precisely
   * than free_rawfile()'s generic "clearing data". dr=0: a failed read must not
   * redraw. */
  if(xctx->raw) {
    dbg(0, "table_read(): discarding the partially built database\n");
    free_rawfile(&xctx->raw, 0, 1);
  }
  return 0;
}

int raw_get_pos(const char *node, double value, int dset, int from_start, int to_end)
{
  int x = -1;
  Raw *raw = xctx->raw;
  int idx = -1;

  if(sch_waves_loaded() >= 0) {
    if(dset >= raw->datasets) dset = raw->datasets - 1;
    if(dset < 0) dset = 0;
    /* ISSUE 0852: a search over a dataset with NO POINTS has no answer, so say
     * so instead of clamping the window to `lastpoint = npoints[dset] - 1` ==
     * -1 and then asking get_raw_value() for point -1. That clamp was the
     * caller half of the SIGSEGV described in get_raw_value() above; the lower
     * bound added there stops the dereference, but arriving at the bisection
     * with start == end == -1 is still asking a question about points that do
     * not exist. -1 is this function's own "not found", the value `x` is
     * already initialised to, and what every out-of-range search returns.
     *
     * The npoints NULL test is not decoration: sch_waves_loaded() (draw.c)
     * tests raw->values / names / schname and raw->level, never the point
     * count and never npoints, so it admits a database this function must not
     * index. That is the same outer-array-only shape as issue 0836's defect. */
    if(!raw->npoints || raw->npoints[dset] <= 0) return -1;
    idx = get_raw_index(node, NULL);
    if(idx >= 0) {
      double vx;
      int start, end;
      int sign, lastpoint = raw->npoints[dset] - 1;
      double vstart, vend;

      start = from_start >= 0 ? from_start : 0;
      end = to_end >= 0 ? to_end : lastpoint;
      if(start > lastpoint) start = lastpoint;
      if(end > lastpoint) end = lastpoint;
      vstart = get_raw_value(dset, idx, start);
      vend = get_raw_value(dset, idx, end);
      sign = (vend > vstart) ? 1 : -1;
      if( sign * value >= sign * vstart && sign * value <= sign * vend) {
        while(1) {
          x = (start + end ) / 2;
          vx = get_raw_value(dset, idx, x);
          if(abs(end - start) <= 1) break;
          if( sign * vx > sign * value) end = x;
          else start = x;
        }
      }
    }
  }

  return x;
}
/* One folded key on the heap; caller frees it. NOT a fixed buffer: a VCD
 * hierarchical name is unbounded (every $scope level joined with '.'), and two
 * long names truncated to a common prefix would fold to one key and be reported
 * as a D2 collision -- both would then stop resolving fuzzily. */
static char *raw_fold_key(const char *name)
{
  char *key = NULL;
  my_strdup2(_ALLOC_ID_, &key, name);
  strtolower(key);
  return key;
}

/* Build Raw.fold_table: strtolower(names[i]) -> i, with -1 for ambiguous.
 * Called at most once per database per mutation, from raw_fold_index(). */
static void raw_build_fold_table(Raw *raw)
{
  int i;
  int_hash_init(&raw->fold_table, HASHSIZE);
  if(!raw->names) return;
  for(i = 0; i < raw->nvars; ++i) {
    char *key;
    Int_hashentry *entry;
    if(!raw->names[i]) continue;
    key = raw_fold_key(raw->names[i]);
    /* XINSERT_NOREPLACE returns NULL when it INSERTED (the key was free) and
     * the existing entry when it did not -- so a non-NULL return here means
     * some earlier name already folded onto this key. */
    entry = int_hash_lookup(&raw->fold_table, key, i, XINSERT_NOREPLACE);
    if(entry && entry->value >= 0 && raw->names[entry->value] &&
       strcmp(raw->names[entry->value], raw->names[i])) {
      /* DECISIONS.md D2: two DIFFERENT stored names fold to one key, so the
       * fuzzy rung must decline rather than guess -- answering a `COUNT` query
       * with an arbitrary `Count` is the failure the rule exists to prevent.
       * First-wins (what XINSERT_NOREPLACE alone would give) is NOT the rule.
       * Byte-identical duplicates are deliberately NOT a collision: ngspice
       * upstream 0073 writes two identical columns with identical names, and
       * declining there would break a lookup that has only one answer. */
      dbg(1, "raw_build_fold_table(): \"%s\" and \"%s\" fold to \"%s\": "
             "no alias for either (DECISIONS.md D2)\n",
             raw->names[entry->value], raw->names[i], key);
      entry->value = -1;
    }
    my_free(_ALLOC_ID_, &key);
  }
}

/* Drop the alias index. MUST be called wherever names[] changes identity or
 * position -- raw_deletevar() re-indexes every name after the deleted one, so a
 * surviving alias would resolve to the wrong column, which is silently wrong
 * data rather than a miss. */
static void raw_fold_table_clear(Raw *raw)
{
  if(raw && raw->fold_table.table) int_hash_free(&raw->fold_table);
}

/* The fuzzy rung: index of the single stored name that folds to name's fold
 * key, or -1 for "no such name" / "ambiguous" / "this database is
 * case_sensitive". */
static int raw_fold_index(Raw *raw, const char *name)
{
  char *key;
  Int_hashentry *entry;
  int idx = -1;

  if(raw->case_sensitive) return -1; /* `distinguish`: EN and en are two signals */
  if(!raw->fold_table.table) raw_build_fold_table(raw);
  key = raw_fold_key(name);
  entry = int_hash_lookup(&raw->fold_table, key, 0, XLOOKUP);
  if(entry && entry->value >= 0) idx = entry->value;
  my_free(_ALLOC_ID_, &key);
  return idx;
}

/* ONE RUNG of the ladder: the exact spelling first, then the case-folded alias.
 * Returns the entry of the REAL name in raw->table, never an alias entry --
 * raw_renamevar() and raw_deletevar() delete by entry->token, so handing them a
 * folded token would leave the real entry behind, pointing at a renamed or
 * shifted column. */
static Int_hashentry *raw_lookup_name(Raw *raw, const char *name)
{
  Int_hashentry *entry = int_hash_lookup(&raw->table, name, 0, XLOOKUP);
  if(!entry) {
    int idx = raw_fold_index(raw, name);
    /* `idx < raw->nvars` is not redundant: it is what makes a stale index a
     * clean miss instead of an out-of-bounds read of names[]. Measured with the
     * invalidation deliberately disabled -- after `raw del` the array is one
     * shorter, and names[nvars] still held the old last pointer in place, so
     * the lookup answered CORRECTLY off freed-shrunk memory and the test that
     * exists to catch a stale index stayed green by luck of the allocator. */
    if(idx >= 0 && idx < raw->nvars && raw->names && raw->names[idx]) {
      entry = int_hash_lookup(&raw->table, raw->names[idx], 0, XLOOKUP);
    }
  }
  return entry;
}

/* THE ONE LOOKUP LADDER (casemode batch item 2, doc/claude/specs/
 * raw_case_mode.md section 9). Given a node, in order:
 *
 *   1  the exact spelling                       v(MidNode)
 *   2  the case-folded alias                    v(midnode), V(MIDNODE), ...
 *   3  the same two, v()-wrapped                MidNode -> v(MidNode) -> v(midnode)
 *   4  the same two, with an `i(v.x` prefix     i(v.x1.vp) -> i(x1.vp)
 *      rewritten to `i(`
 *   5  rungs 1 to 4 once more, on the query     i(x1.xm1:d) -> i(x1.xm1.d)
 *      with every `:` written as `.`
 *
 * Rung 5 exists because read_dataset() stores every `:` of a variable name as
 * `.` (its Xyce hierarchy-separator transform), while a caller may hold the name
 * from the other side of that transform: ngspice writes a `.probe` terminal
 * current as `i(x1.xm1:d)`, and that file spelling is what an ASE-L Outputs row
 * or a Calculator expression carries. A miss here is silent for two consumers --
 * `xschem raw value` answers an empty string and `xschem raw add` registers a
 * column of zeros -- so the file spelling has to resolve, not merely be refused.
 * It runs LAST and only for a query that holds a `:`: a name rungs 1 to 4
 * resolve never reaches it, and neither does a colon-free query.
 * The stored names keep their dots; this is a lookup rung, not a rename.
 *
 * Rung 2 (and the folded half of 3, 4 and 5) is the whole of the case
 * insensitivity the deleted read-path fold used to provide, and it is
 * suppressed for a `distinguish` database (Raw.case_sensitive).
 *
 * IT DOES NOT MUTATE THE QUERY. The old ladder did -- strtoupper() then
 * strtolower() in place -- so by the time it built the `v(%s)` rung the query
 * was already lowercased, and `MidNode` could only ever probe `v(midnode)`.
 * That is why every BARE mixed-case name missed after item 1, including the
 * correctly spelled one, and why the `i(v.x` rung could not see an uppercase
 * query. Each rung here starts from the caller's own spelling and asks for the
 * fold explicitly.
 *
 * The `@dev[param]` shape (`i(@R.X1.Rq[i])`, what `.options savecurrents`
 * writes under `preserve`) needs no rung of its own: it is an ordinary stored
 * name, so rungs 1-2 resolve it, which the pre-item-2 ladder could not do
 * because it never looked at a folded form of a stored name at all.
 *
 * ASK A NAMED DATABASE: get_raw_index_in(). get_raw_index() is this ladder run
 * against xctx->raw, and it is still the only entry point anything in the
 * schematic or the viewer should use. The Raw* form exists for ONE caller --
 * the lazy ngspice::ngspice_data view (casemode item 5b, DECISIONS.md D3),
 * which is pinned to the database that PUBLISHED, not to whichever database is
 * current when a script happens to read the array. The eager array froze the
 * publisher's numbers at publish time; a lazy view that resolved against
 * xctx->raw would silently start answering out of another database after a
 * `raw switch`, which is a different answer to the same question.
 * Splitting the function is all that keeps that honest: there is still exactly
 * one ladder, and the two entry points differ only in which Raw they ask. */

/* Rungs 1 to 4 of the ladder above for ONE spelling of the query: the entry of
 * the stored name it resolves to, or NULL. get_raw_index_in() runs it on the
 * caller's spelling and, for rung 5, on the dotted one. */
static Int_hashentry *raw_lookup_rungs(Raw *raw, const char *node)
{
  char vnode[512];
  Int_hashentry *entry;

  entry = raw_lookup_name(raw, node);                /* rungs 1 and 2 */
  if(!entry) {                                       /* rung 3: v() wrap */
    my_snprintf(vnode, S(vnode), "v(%s)", node);
    entry = raw_lookup_name(raw, vnode);
  }
  /* Rung 4: ngspice names the current of a voltage source inside subcircuit
   * x1 `i(v.x1.vp)` in some versions and `i(x1.vp)` in others; drop the `v.`.
   * The prefix test is now case-INSENSITIVE and ANCHORED at offset 0.
   *
   * WHY case-insensitive, stated the right way round (an earlier revision of
   * this comment had the history backwards): the old ladder reached this rung
   * in ANY casing, because the in-place strtolower() two rungs up had already
   * destroyed the query's case -- `I(V.X1.VP)` arrived here as `i(v.x1.vp)`.
   * What broke the rung was item 1, which stopped folding the STORED name: the
   * lowercased probe `i(x1.vp)` no longer matched a stored `i(X1.Vp)`. The
   * ladder no longer mutates the query, so the test must be case-blind against
   * the caller's own spelling, and the rewritten name goes back through
   * raw_lookup_name() so the folded rung can still find a stored `i(X1.Vp)`.
   *
   * ANCHORED: the old strstr() matched anywhere but then rewrote inode[2] and
   * inode[3] regardless, so a match at any other offset produced a garbage
   * string -- e.g. "xi(v.x1.vp)" probed "i(.x1.vp)". Anchoring removes only
   * that garbage path; no name it could ever have found is lost. A database
   * that really does store the garbage spelling is what test check CS39f
   * measures: the anchored form declines it, an unanchored one resolves it. */
  if(!entry && !my_strncasecmp(node, "i(v.x", 5)) {
    my_snprintf(vnode, S(vnode), "i(%s", node + 4);
    entry = raw_lookup_name(raw, vnode);
  }
  return entry;
}

int get_raw_index_in(Raw *raw, const char *node, Int_hashentry **entry_ret)
{
  Int_hashentry *entry = NULL;

  dbg(1, "get_raw_index_in(): node=%s\n", node);
  if(raw) {
    entry = raw_lookup_rungs(raw, node);             /* rungs 1 to 4 */
    /* Rung 5: the query spells a `:` that read_dataset() stored as `.`. One retry,
     * on a copy holding no `:` at all, so there is nothing left to retry. The copy
     * is on the heap for raw_fold_key()'s reason: a name has no upper bound, and a
     * truncated copy would ask for a different name. */
    if(!entry && strchr(node, ':')) {
      char *dotted = NULL, *p;
      my_strdup2(_ALLOC_ID_, &dotted, node);
      for(p = dotted; *p; ++p) if(*p == ':') *p = '.';
      entry = raw_lookup_rungs(raw, dotted);
      my_free(_ALLOC_ID_, &dotted);
    }
  }
  if(entry_ret) *entry_ret = entry;
  if(entry) return entry->value;
  return -1;
}

int get_raw_index(const char *node, Int_hashentry **entry_ret)
{
  if(sch_waves_loaded() >= 0) return get_raw_index_in(xctx->raw, node, entry_ret);
  if(entry_ret) *entry_ret = NULL;
  return -1;
}

/* store calculated custom graph data for later retrieval as in running average calculations
 * what:
 * 0: clear data
 * 1: store value
 * 2: retrieve value
 */
static double ravg_store(int what , int i, int p, int last, double value)
{
  static int imax = 0;
  static double **arr = NULL;
  int j;

  /*
  dbg(0, "ravg_store: what= %d i= %d p= %d last= %d value=%g\n",
              what, i, p, last, value);
  */
  /* issue 2043: ONE ARRAY OF POINTS PER TOKEN THAT STORES, made at its first
   * store. The table is indexed by the token's place in the expression, and
   * every slot up to the storing token's used to get an array of last + 1
   * doubles of its own: a ravg() or a del() late in a long expression asked
   * for (its place + 4) arrays, and with the limit of tokens raised (STACKMAX)
   * that is hundreds of megabytes on a long sweep. The slots of the tokens
   * that never store stay NULL. A slot never stored to reads 0.0; an
   * allocation that fails stores nothing (it was written through). */
  if(what == 2) {
    if(i < 0 || i >= imax || !arr[i]) return 0.0;
    return arr[i][p];
  } else if(what == 1) {
    if(i >= imax) {
      int new_size = i + 4;
      double **grown = my_calloc(_ALLOC_ID_, new_size, sizeof(double *));
      if(!grown) return 0.0;
      for(j = 0; j < imax; ++j) grown[j] = arr[j];
      my_free(_ALLOC_ID_, &arr);
      arr = grown;
      imax = new_size;
    }
    if(!arr[i]) arr[i] = my_calloc(_ALLOC_ID_, last + 1, sizeof(double));
    if(arr[i]) arr[i][p] = value;
  } else if(what == 0 && imax) {
    int made = 0;
    for(j = 0; j < imax; ++j) {
      if(arr[j]) made++;
      my_free(_ALLOC_ID_, &arr[j]);
    }
    /* level 1: read by band CD13 of tests/headless/test_ac_real_difference_2043.tcl */
    dbg(1, "ravg_store(): %d array(s) of points made for a table of %d\n", made, imax);
    my_free(_ALLOC_ID_, &arr);
    imax = 0;
  }
  return 0.0;
}

/* issue 2043: the most tokens of one expression, plus 2. It was 200. A sum of AC
 * signals is written out by its real and imaginary parts (calc::ix_cx_join in
 * src/calculator.tcl), and a designer's row is then far longer than its text:
 * the phase of a closed-loop gain T/(1+T) with T a ratio of two differences is
 * 757 tokens. The bound sizes the two arrays of plot_raw_custom_data() below:
 * one Stack1 per token (parse stack) and one double per operand (value stack,
 * never deeper than the tokens). It also bounds the table of ravg_store()
 * above: one pointer per token up to the last ravg() or del() of the
 * expression, and one array of points for each of those tokens alone.
 * calc::rpn_maxtokens mirrors the bound, and band CE13 of
 * tests/headless/test_calc_engine.tcl reads this line. */
#define STACKMAX 2000
#define SPICE_NODE 1
#define NUMBER 2
#define PLUS 3
#define MINUS 4
#define MULT 5
#define DIVIS 6
#define POW 7
#define SIN 8
#define COS 9
#define EXP 10
#define LN 11
#define LOG10 12
#define ABS 13
#define SGN 14
#define SQRT 15
#define TAN 16
#define TANH 17
#define INTEG 18
#define AVG 19
#define DERIV 20
#define DERIV2 21 /* 3 point deriv */
#define EXCH 22
#define DUP 23
#define RAVG 24 /* running average */
#define DB20 25
#define DERIV0 26 /* derivative to first sweep variable, regardless of specified sweep_idx */
#define DERIV20 27 /* 3 point derivative to first sweep variable, regardless of specified sweep_idx */
#define PREV 28 /* previous point */
#define DEL 29 /* delay by an anount of sweep axis distance */
#define MAX 30 /* clip data above given argument */
#define MIN 31 /* clip data below given argument */
#define ATAN 32
#define ASIN 33
#define ACOS 34
#define COSH 35
#define SINH 36
#define ATANH 37
#define ACOSH 38
#define ASINH 39
#define IDX 40 /* index of point in raw file (0, 1, 2, ...) */
#define REAL 41
#define IMAG 42
#define GT 43 /* greater than */
#define LT 44 /* greater than */
#define EQ 45
#define NE 46
#define GE 47
#define LE 48
#define COND 49 /* conditional expression: X cond Y ? --> X if conf == 1 else Y */
#define CPH 50 /* continuous phase. Instead of -180..+180 avoid discontinuities */
#define PI 51
#define K 52
#define E 53
#define Q 54
#define ATAN2D 55 /* issue 2043: Y X atan2d() --> angle of the point (X, Y), degrees, in (-180, 180] */


#define ORDER_DERIV 1 /* 1 or 2: 1st order or 2nd order differentiation. 1st order is faster */

typedef struct {
  int i;
  double d;
  int idx; /* spice index node */
  double prevy;
  double prevprevy;
  double prev;
  int prevp;
} Stack1;

/* First absolute point of the dataset that absolute point `point` belongs to,
 * 0 if the database has no dataset table.  ISSUE 1650: this walk is NOT new --
 * it is the body of plot_raw_custom_data()'s `del()` token arm, the one token
 * that was already dataset-aware, lifted here so the clamp below and del()
 * cannot drift apart.  NOT verbatim: the multi-OP exemption below is new, and
 * it therefore changes del() too -- see the del() arm.  A hand-written second
 * copy is the same defect one
 * level up (CLAUDE.md; row X1 of tests/headless/test_snprintf_fmt_1608.tcl).
 * The loop returns the containing dataset's start for every point a caller can
 * legitimately pass.  A `point` at or past allpoints falls out with allpoints
 * rather than with any dataset's start -- stated because it is NOT obvious from
 * the loop, and reachable by no caller: raw_add_vector() guards `ofs >=
 * allpoints`, the four `ofs` sites are bounded by npoints[dset], and the four
 * visible-run sites have first <= last < allpoints. */
static int raw_dataset_start(int point)
{
  int d, t = 0, start = 0;
  if(!xctx->raw || !xctx->raw->npoints) return 0;
  /* ISSUE 1650, THE MULTI-OP EXEMPTION, and the clamp above REGRESSES the
   * marker/cursor readout without it.
   *
   * A parametric .op writes ONE single-point dataset per parameter value, and
   * every door in src/draw.c plots such a database as ONE pseudo-sweep -- so
   * for the purpose of the clamp the whole file is one dataset.  FOUR doors
   * need this and cannot get it from the coalesce: graph_marker_sample(),
   * graph_point_at(), find_closest_wave() and wave_hilight_envelope() walk the
   * REAL dataset table
   * and pass `(ofs, ofs_end - 1)`, which on such a database is `first == last`,
   * and they do NOT apply the transform graph_x_extent(), graph_fullyzoom() and
   * draw_graph() apply.  Before the clamp the backward widening of the token
   * scan reached into the neighbouring "datasets" -- which on this database are
   * the neighbouring sweep points, and exactly what the opcode wants -- and the
   * clamp removes precisely that, degenerating every stateful opcode to its
   * `p == first` reset.  Measured on a 4-dataset single-point OP raw
   * (sweep 1,2,4,7 and v(out) 2,5,13,22) through `xschem graph_marker add_at`:
   *   v(out) deriv()  {0 3 4 3}  -> {0 0 0 0}      -> {0 3 4 3} with this
   *   v(out) prev()   {2 2 5 13} -> {2 5 13 22}    -> {2 2 5 13}
   *   v(out) integ()  {0 3.5 18 52.5} -> {0 0 0 0} -> restored
   *   v(out) deriv2() {0 3 4.67 2.4}  -> {0 0 0 0} -> restored
   *
   * IT GOES HERE, not as a fourth copy of the coalesce, because this function
   * is the SINGLE place the clamp asks "where does this dataset begin" -- one
   * definition and two call sites, asserted by row DS12 of
   * tests/headless/test_divis_zero_1628.tcl -- so one condition covers the
   * marker door, find_closest_wave(), wave_hilight_envelope() and any site
   * added later.  Fenced by band DS14 of that suite, which is the cell DS10
   * (the Tcl door on a multi-OP raw) and DS13 (the marker door on a tran raw)
   * between them left open. */
  if(xctx->raw->sim_type && !strcmp(xctx->raw->sim_type, "op") &&
     xctx->raw->datasets > 1 && xctx->raw->npoints[0] == 1) return 0;
  for(d = 0; d < xctx->raw->datasets; d++) {
    t += xctx->raw->npoints[d];
    if(t > point) break;
    start = t;
  }
  return start;
}

/* Is token `n` WHOLE a number, as the number arm of plot_raw_custom_data() and
 * atof_spice() read one?  `end` is where strtod() stopped in it (end > n).
 * Issue 2163: the arm took every token strtod() could START, and atof_spice()
 * reads the leading number and one scale letter after it, so `2*v(out)`, `1k5`
 * and `1_0` were read as 2, 1000 and 1 and the rest was dropped with no word.
 * A number is what strtod() takes (2, -2, .5, 1e3, 0x10), then nothing or a
 * UNIT: the scale and a unit (2m, 1meg, 2ms, 10pF, 5v, 1V/s, 100%).  A unit
 * holds only ASCII letters, `%`, the degree sign (U+00B0), the ohm sign
 * (U+2126) and the Greek capital omega (U+03A9), and `/` where it is not the
 * unit's first character; no digit, nothing else (the micro sign is none:
 * `10` and a micro sign read 10).  The token is UTF-8, so the three signs are
 * their bytes here.  A token that is not a number goes to the name arm: it
 * reads the vector of that name, or the expression is refused as an unknown
 * name is.
 * `inf` and `nan` are numbers when they are the whole token; with more after
 * them (`info`, `nand`) the token is a name.
 * The sscanf() is atof_spice()'s own first step: it takes no number out of
 * `2e` or `1.5eV` (an exponent with no digits) and atof_spice() then answers
 * 0, so such a token is no number either.
 * The Tcl mirror is wviewer::rpn_number (src/wave_viewer.tcl); band NT4 of
 * tests/headless/test_calc_number_token_2163.tcl holds the two together. */
static int rpn_number(const char *n, const char *end)
{
  double d;
  const unsigned char *p = (const unsigned char *)n;

  if(!*end) return 1;
  if(*p == '+' || *p == '-') p++;
  if(!(*p >= '0' && *p <= '9') && *p != '.') return 0;
  p = (const unsigned char *)end;
  if(*p == '/') return 0; /* a `/` is not a unit's first character: 3/4, 1/x */
  while(*p) {
    if((*p >= 'a' && *p <= 'z') || (*p >= 'A' && *p <= 'Z') || *p == '%' || *p == '/') p++;
    else if(p[0] == 0xC2 && p[1] == 0xB0) p += 2;                 /* U+00B0, the degree sign */
    else if(p[0] == 0xCE && p[1] == 0xA9) p += 2;                 /* U+03A9, Greek capital omega */
    else if(p[0] == 0xE2 && p[1] == 0x84 && p[2] == 0xA6) p += 3; /* U+2126, the ohm sign */
    else return 0;
  }
  return sscanf(n, "%lf", &d) == 1;
}

int plot_raw_custom_data(int sweep_idx, int first, int last, const char *expr, const char *yname)
{
  int i, p, idx;
  /* ISSUE 1650 part 2: the caller's `first`, before the token scan widens it */
  int first_in = first;
  const char *n;
  char *endptr, *ntok_copy = NULL, *ntok_save, *ntok_ptr;
  Stack1 stack1[STACKMAX];
  double stack2[STACKMAX]={0}, tmp, result, avg;
  int stackptr1 = 0, stackptr2 = 0;
  SPICE_DATA *y;
  SPICE_DATA *x = xctx->raw->values[sweep_idx];
  SPICE_DATA *sweepx = xctx->raw->values[0];

  /* dbg(0, "sweep_idx=%d first=%d last=%d expr=%s, yname=%s\n",
   *    sweep_idx, first, last, expr ? expr : "<NULL>", yname ? yname: "<NULL>");
   */
  y = xctx->raw->values[xctx->raw->nvars]; /* custom plot data column */
  if(yname != NULL) {
    int yidx = get_raw_index(yname, NULL);
    if(yidx >= 0) {
      y = xctx->raw->values[yidx]; /* provided index */
    }
  }
  my_strdup2(_ALLOC_ID_, &ntok_copy, expr);
  ntok_ptr = ntok_copy;
  dbg(1, "plot_raw_custom_data(): expr=%s, first=%d, last=%d\n", expr, first, last);
  /* the six blanks of C's isspace(): the viewer's check (wviewer::rpn_split)
   * and the Calculator (calc::rpn_tokens) split a text at the same six, so a
   * line that ends in a carriage return is not one token with it (issue 2163) */
  while( (n = my_strtok_r(ntok_ptr, " \t\n\r\f\v", "", 0, &ntok_save)) ) {
    if(stackptr1 >= STACKMAX -2) {
      dbg(0, "stack overflow in graph expression parsing. Interrupted\n");
      my_free(_ALLOC_ID_, &ntok_copy);
      return -1;
    }
    ntok_ptr = NULL;
    dbg(1, "  plot_raw_custom_data(): n = %s\n", n);
    if(!strcmp(n, "+")) stack1[stackptr1++].i = PLUS;
    else if(!strcmp(n, "==")) stack1[stackptr1++].i = EQ;
    else if(!strcmp(n, "!=")) stack1[stackptr1++].i = NE;
    else if(!strcmp(n, ">")) stack1[stackptr1++].i = GT;
    else if(!strcmp(n, "<")) stack1[stackptr1++].i = LT;
    else if(!strcmp(n, ">=")) stack1[stackptr1++].i = GE;
    else if(!strcmp(n, "<=")) stack1[stackptr1++].i = LE;
    else if(!strcmp(n, "-")) stack1[stackptr1++].i = MINUS;
    else if(!strcmp(n, "*")) stack1[stackptr1++].i = MULT;
    else if(!strcmp(n, "/")) stack1[stackptr1++].i = DIVIS;
    else if(!strcmp(n, "**")) stack1[stackptr1++].i = POW;
    else if(!strcmp(n, "?")) stack1[stackptr1++].i = COND; /* conditional expression */
    else if(!strcmp(n, "atan()")) stack1[stackptr1++].i = ATAN;
    else if(!strcmp(n, "atan2d()")) stack1[stackptr1++].i = ATAN2D;
    else if(!strcmp(n, "cph()")) stack1[stackptr1++].i = CPH;
    else if(!strcmp(n, "asin()")) stack1[stackptr1++].i = ASIN;
    else if(!strcmp(n, "acos()")) stack1[stackptr1++].i = ACOS;
    else if(!strcmp(n, "tan()")) stack1[stackptr1++].i = TAN;
    else if(!strcmp(n, "sin()")) stack1[stackptr1++].i = SIN;
    else if(!strcmp(n, "cos()")) stack1[stackptr1++].i = COS;
    else if(!strcmp(n, "abs()")) stack1[stackptr1++].i = ABS;
    else if(!strcmp(n, "sgn()")) stack1[stackptr1++].i = SGN;
    else if(!strcmp(n, "sqrt()")) stack1[stackptr1++].i = SQRT;
    else if(!strcmp(n, "tanh()")) stack1[stackptr1++].i = TANH;
    else if(!strcmp(n, "cosh()")) stack1[stackptr1++].i = COSH;
    else if(!strcmp(n, "sinh()")) stack1[stackptr1++].i = SINH;
    else if(!strcmp(n, "atanh()")) stack1[stackptr1++].i = ATANH;
    else if(!strcmp(n, "acosh()")) stack1[stackptr1++].i = ACOSH;
    else if(!strcmp(n, "asinh()")) stack1[stackptr1++].i = ASINH;
    else if(!strcmp(n, "exp()")) stack1[stackptr1++].i = EXP;
    else if(!strcmp(n, "ln()")) stack1[stackptr1++].i = LN;
    else if(!strcmp(n, "log10()")) stack1[stackptr1++].i = LOG10;
    else if(!strcmp(n, "integ()")) {
      if(first > 0) first--;
      stack1[stackptr1++].i = INTEG;
    }
    else if(!strcmp(n, "avg()")) stack1[stackptr1++].i = AVG;
    else if(!strcmp(n, "ravg()")) stack1[stackptr1++].i = RAVG;
    else if(!strcmp(n, "max()")) stack1[stackptr1++].i = MAX;
    else if(!strcmp(n, "min()")) stack1[stackptr1++].i = MIN;
    else if(!strcmp(n, "im()")) stack1[stackptr1++].i = IMAG;
    else if(!strcmp(n, "re()")) stack1[stackptr1++].i = REAL;
    else if(!strcmp(n, "pi()")) stack1[stackptr1++].i = PI;
    else if(!strcmp(n, "k()")) stack1[stackptr1++].i = K; /* Boltzman constant */
    else if(!strcmp(n, "e()")) stack1[stackptr1++].i = E; 
    else if(!strcmp(n, "q()")) stack1[stackptr1++].i = Q; /* electron charge */
    else if(!strcmp(n, "del()")) {
      /* set 'first' to beginning of dataset containing 'first'.  The walk
       * itself now lives in raw_dataset_start() above (issue 1650), so this is
       * no longer the only copy of it.  ⚠ NOT unchanged: that function carries
       * the multi-OP exemption, so on a parametric .op del() now snaps to 0
       * instead of to the single-point "dataset", which REPAIRS it -- at the
       * marker door `v(out) 2.0 del()` read {2 5 13 22} before and {2 5 5 13}
       * now, and {2 5 5 13} is what the same four points spelled as ONE dataset
       * give.  A fifth opcode the exemption fixes; band DS14 drives it. */
      first = raw_dataset_start(first);
      stack1[stackptr1++].i = DEL;
    }
    else if(!strcmp(n, "db20()")) stack1[stackptr1++].i = DB20;
    else if(!strcmp(n, "deriv()")) {
      stack1[stackptr1++].i = DERIV;
      if(first > 0) first--;
      if(first > 0) first--;
    }
    else if(!strcmp(n, "deriv0()")) {
      stack1[stackptr1++].i = DERIV0; /* derivative calculation to first sweep var */
      if(first > 0) first--;
      if(first > 0) first--;
    }
    else if(!strcmp(n, "deriv2()")) { /* 3 point derivative calculation */
      stack1[stackptr1++].i = DERIV2;
      if(first > 0) first--;
      if(first > 0) first--;
    }
    else if(!strcmp(n, "deriv20()")) { /* 3 point derivative calculation to first sweep var */
      stack1[stackptr1++].i = DERIV20;
      if(first > 0) first--;
      if(first > 0) first--;
    }
    else if(!strcmp(n, "prev()")) {
      stack1[stackptr1++].i = PREV;
      if(first > 0) first--;
    }
    else if(!strcmp(n, "exch()")) stack1[stackptr1++].i = EXCH;
    else if(!strcmp(n, "dup()")) stack1[stackptr1++].i = DUP;
    else if(!strcmp(n, "idx()")) stack1[stackptr1++].i = IDX;
    else if( (strtod(n, &endptr), endptr) > n && rpn_number(n, endptr)) { /* NUMBER */
      stack1[stackptr1].i = NUMBER;
      stack1[stackptr1++].d = atof_spice(n);
    }
    else { /* SPICE_NODE, or a token that only begins with a number (issue 2163) */
      idx = get_raw_index(n, NULL);
      if(idx == -1) {
        dbg(1, "plot_raw_custom_data(): no data found: %s\n", n);
        my_free(_ALLOC_ID_, &ntok_copy);
        return -1; /* no data found in raw file */
      }
      stack1[stackptr1].i = SPICE_NODE;
      stack1[stackptr1].idx = idx;
      stackptr1++;
    }
  } /* while(n = my_strtok_r(...) */
  /* The token scan WIDENS the evaluation window backwards: integ(), deriv*()
   * and prev() decrement `first`, del() pulls it all the way back to the start
   * of the dataset containing it (spec doc/claude/specs/calculator.md 3.2).
   * The caller's `first` is printed above; this is the window actually
   * evaluated, and it is what tests/headless/test_del_negative_arg.tcl DN12
   * asserts.
   *
   * WARN THIS COMMENT SAID "the graph door (src/draw.c:9171, :9221) is the ONLY
   * caller that passes a first > 0" AND IT WAS WRONG TWICE -- corrected
   * 2026-10-01 under issue 1628, which depended on knowing exactly which
   * callers reach a first > 0 and found the receipt repeating this sentence.
   * Wrong about the COUNT: there are EIGHT call sites in draw.c, and they split
   * into TWO families that mean different things --
   *   - four pass `ofs` / `ofs_end - 1`, the DATASET offset, so first > 0 on
   *     every dataset after the first (the node-plot, marker and annotate
   *     doors);
   *   - four pass a local `first` that is a VISIBLE-RUN scan variable, set by
   *     walking points and stopping where a plottable run begins. That is
   *     > 0 on a single-dataset raw whenever the run does not start at point 0
   *     -- a zoomed x range, or leading unplottable points.
   * And wrong in FORM: bare file:line citations, which had rotted by ~350
   * lines by the time anyone read them. Cite by symbol; the engine's callers
   * are found with `grep -n 'plot_raw_custom_data(' src/draw.c`. The one
   * caller that passes first = 0 unconditionally is raw_add_vector() in this
   * file, which is the Calculator's and `xschem raw add`'s door. */

  /* ISSUE 1650 part 2: THE WIDENING MUST NOT LEAVE THE CALLER'S DATASET.
   *
   * The decrements above are dataset-blind.  Handed a `first` that is a
   * dataset offset -- which every `ofs` call site in draw.c passes, and which
   * raw_add_vector() now passes too -- the scan pulls the window back into the
   * PREVIOUS dataset, and the point loop below WRITES there: `y[p] =
   * stack2[0]` runs for every p from `first`, so the reset value of this
   * dataset's pass lands on the previous dataset's last point(s) and destroys
   * what that dataset's own pass computed.  Measured on
   * tests/headless/data/calc_fixture.raw before this clamp: `v(sq) integ()` at
   * dataset 0's last point went from 0.0033999999999999989 (correct) to 0, and
   * `v(lp) deriv2()` there from 9.9378907186520919 to 17.000849879930215.  The
   * boundary contamination of this dataset's own values stays too, because the
   * seam trapezoid is still inside the window -- so the per-dataset loop
   * WITHOUT this clamp cures nothing and breaks something.
   *
   * It also repairs the integ()-then-del() compound: del()'s snap above is fed
   * integ()'s already-decremented `first`, so it resolves to the PREVIOUS
   * dataset's start and the window became the whole file.
   *
   * raw_dataset_start(0) is 0, so this is a no-op for every caller that passes
   * first = 0, and a no-op for a visible-run `first` whose widening stays
   * inside its own dataset -- which is the whole single-dataset case.  It fires
   * only where the widening would cross a dataset boundary.
   *
   * Fenced by band DS of tests/headless/test_divis_zero_1628.tcl; DS9 asserts
   * the window printed on the next line, which is the only place it is visible.
   */
  if(first < first_in) {
    int ds_start = raw_dataset_start(first_in);
    if(first < ds_start) first = ds_start;
  }
  dbg(1, "plot_raw_custom_data(): evaluated window: first=%d, last=%d\n", first, last);
  my_free(_ALLOC_ID_, &ntok_copy);
  for(p = first ; p <= last; p++) {
    stackptr2 = 0;
    for(i = 0; i < stackptr1; ++i) {
      if(stack1[i].i == NUMBER) { /* number */
        stack2[stackptr2++] = stack1[i].d;
      }
      else if(stack1[i].i == PI) stack2[stackptr2++] = XSCH_PI;
      else if(stack1[i].i == K) stack2[stackptr2++] = 1.380649e-23; /* Boltzman constant */
      else if(stack1[i].i == E) stack2[stackptr2++] = exp(1);
      else if(stack1[i].i == Q) stack2[stackptr2++] = 1.602176634e-19; /* electron charge */
      else if(stack1[i].i == IDX) {
        stack2[stackptr2++] = (double)p;
      }
      else if(stack1[i].i == SPICE_NODE && stack1[i].idx < xctx->raw->nvars) { /* spice node */
        stack2[stackptr2++] =  xctx->raw->values[stack1[i].idx][p];
      }
      if(stackptr2 > 2) { /* 3 argument operators */
        if(stack1[i].i == COND) { /*  X cond Y ? --> X if conf == 1 else Y */
          /* LEVEL 1, because this is PER-POINT TRACING. (⚠ An earlier revision
           * of this comment said "like every other dbg() in this function" and
           * that is FALSE: the stack-overflow report further up is
           * `dbg(0, "stack overflow in graph expression parsing. Interrupted")`
           * and is CORRECTLY level 0 -- it fires once, for a real error the user
           * must see, where this one fired once per evaluated point for a
           * perfectly ordinary expression. The distinction is one-shot error
           * versus per-point trace, not a blanket rule about the function, and
           * the row that re-measures this reads only the COND arm so it could
           * never have caught the overclaim.) At level 0 it
           * printed UNCONDITIONALLY -- debug_var is 0 on an ordinary run
           * (xinit.c) -- one line of operand triples per EVALUATED POINT, on
           * every path. raw_add_vector() evaluates over
           * `0 .. raw->allpoints - 1`, i.e. every point of every dataset, so a
           * single `xschem raw add x {... ?}` wrote one line per point of the
           * whole file to stderr. `?` is one of the twelve keys on the
           * Calculator's keypad (calculator_batch RULING-2), so the first user
           * to press it and Evaluate flooded their terminal, and the volume
           * scales with the transient's length. Band CE11 of
           * tests/headless/test_calc_engine.tcl COUNTS the lines through the
           * `xschem log` verb; no figure is quoted here, because a comment is
           * the one artefact in this tree that nothing re-runs. */
          dbg(1, "%g %g %g\n",  stack2[stackptr2 - 3],  stack2[stackptr2 - 2],  stack2[stackptr2 - 1]);
          stack2[stackptr2 - 3] = stack2[stackptr2 - 2] ? stack2[stackptr2 - 3] : stack2[stackptr2 - 1];
          stackptr2 -= 2;
        }
      }
      if(stackptr2 > 1) { /* 2 argument operators */
        switch(stack1[i].i) {
          case PLUS:
            stack2[stackptr2 - 2] = stack2[stackptr2 - 2] + stack2[stackptr2 - 1];
            stackptr2--;
            break;
          case MINUS:
            stack2[stackptr2 - 2] = stack2[stackptr2 - 2] - stack2[stackptr2 - 1];
            stackptr2--;
            break;
          case EQ:
            stack2[stackptr2 - 2] = (stack2[stackptr2 - 2] == stack2[stackptr2 - 1]);
            stackptr2--;
            break;
          case NE:
            stack2[stackptr2 - 2] = (stack2[stackptr2 - 2] != stack2[stackptr2 - 1]);
            stackptr2--;
            break;
          case GT:
            stack2[stackptr2 - 2] = (stack2[stackptr2 - 2] > stack2[stackptr2 - 1]);
            stackptr2--;
            break;
          case LT:
            stack2[stackptr2 - 2] = (stack2[stackptr2 - 2] < stack2[stackptr2 - 1]);
            stackptr2--;
            break;
          case GE:
            stack2[stackptr2 - 2] = (stack2[stackptr2 - 2] >= stack2[stackptr2 - 1]);
            stackptr2--;
            break;
          case LE:
            stack2[stackptr2 - 2] = (stack2[stackptr2 - 2] <= stack2[stackptr2 - 1]);
            stackptr2--;
            break;
          case MULT:
            stack2[stackptr2 - 2] = stack2[stackptr2 - 2] * stack2[stackptr2 - 1];
            stackptr2--;
            break;
          case DIVIS:
            if(stack2[stackptr2 - 1]) {
              stack2[stackptr2 - 2] = stack2[stackptr2 - 2] / stack2[stackptr2 - 1];
            } else if(stack2[stackptr2 - 2] == 0.0) {
              stack2[stackptr2 - 2] = 0;
            } else {
              /* x/0 with x != 0: HOLD THE PREVIOUS OUTPUT. The heuristic is
               * deliberate -- a transient zero crossing in a divisor must not
               * destroy a whole trace -- and issue 1628 did not remove it; it
               * fixed the INDEX. `y` is the destination column base and this
               * loop is `for(p = first; p <= last; p++)`, so `y[p - 1]` is the
               * previous point THIS pass computed ONLY while p > first:
               *   p == 0 (what raw_add_vector() passes, first = 0) read y[-1],
               *     one SPICE_DATA BEFORE the column -- undefined behaviour,
               *     and the user saw a confident garbage number (`1 0 /` in the
               *     Calculator answered 8.068092e-321, and the same expression
               *     gave three different values on three doors).
               *   p == first > 0 (what the graph door passes: ofs is the offset
               *     of the dataset the point lives in) read y[first - 1], which
               *     is IN BOUNDS and therefore invisible to valgrind, but was
               *     never written by this pass -- stale data from whatever last
               *     used the shared scratch column. That is landmine L2 of
               *     doc/claude/specs/calculator.md arriving from inside the
               *     engine: the same point answered 4, then 400, purely because
               *     an unrelated expression had been plotted in between.
               * At p == first there is no previous point, so the answer is 0 --
               * the choice this very switch already makes for 0/0 two lines up,
               * which makes it this function's own convention rather than a new
               * one, and the minimum behavioural change. Rejecting the whole
               * expression (`return -1`, what an unresolvable vector name does)
               * was considered and rejected: it would turn a cosmetic
               * first-point glitch into a vanished trace for every existing
               * graph that currently survives a transient zero divisor.
               * Fenced by tests/headless/test_divis_zero_1628.tcl -- DZ1/DZ3c
               * the p == 0 half, DZ2 the first > 0 half, DZ3a/DZ3b the
               * heuristic itself, DZ5 the memory property under valgrind, DZ6
               * the index shape. Twin defect, same function, already fixed:
               * issue 0325 and tests/headless/test_del_negative_arg.tcl. */
              stack2[stackptr2 - 2] = p > first ? y[p - 1] : 0.0;
            }
            stackptr2--;
            break;
          case DEL:
            tmp = stack2[stackptr2 - 1];
            /* A NEGATIVE (or NaN) delay is rejected -- issue 0325. The search
             * below only ever walks FORWARD from the previous match, so it can
             * never produce a left shift; with tmp < 0 the `delta > tmp` test
             * is true at every point, the walk ran off the end of the window
             * and read x[last + 1] (one element past the column allocated in
             * read_raw_data_block()), while stack1[i].prevp was still the
             * uninitialised local -- the `fabs(x[p] - x[first]) <= tmp` arm
             * below is what normally seeds it at p == first, and a negative
             * tmp never takes that arm. Rejected the way an unresolvable
             * vector name is rejected (spec section 3.1): the whole
             * evaluation returns -1. With a constant argument -- the only
             * form a generated expression emits -- that happens at
             * p == first, before the first y[p] store, so the destination
             * column is not touched at all. */
            if(!(tmp >= 0.0)) {
              dbg(1, "plot_raw_custom_data(): del() delay must be >= 0 (got %g),"
                     " expression rejected\n", tmp);
              ravg_store(0, 0, 0, 0, 0.0); /* clear data */
              return -1;
            }
            if(p == first) stack1[i].prevp = first; /* never read it uninitialised */
            ravg_store(1, i, p, last, stack2[stackptr2 - 2]);
            if(fabs(x[p] - x[first]) <= tmp) {
              result = stack2[stackptr2 - 2];
              stack1[i].prevp = first;
            } else {
              double delta =  fabs(x[p] - x[stack1[i].prevp]);
              /* `< last`, not `<= last`: the old bound let prevp reach
               * last + 1 and index both x[] and ravg_store()'s arr[i][]
               * (my_calloc()ed with last + 1 doubles, save.c ravg_store())
               * one element past their end. For a non-negative tmp the bound
               * is unreachable anyway -- prevp <= p <= last and delta is 0 at
               * prevp == p, so `delta > tmp` stops the walk first -- which is
               * why this cannot change what a positive del() returns.
               * Issue 0325. */
              while(stack1[i].prevp < last && delta > tmp) {
                stack1[i].prevp++;
                delta = fabs(x[p] - x[stack1[i].prevp]);
              }
              /* choose the closest:  stack1[i].prev or stack1[i].prev - 1 */
              if( stack1[i].prevp > 0) {
                double delta1 =  fabs(x[p] - x[stack1[i].prevp-1]);
                if(fabs(delta1 - tmp) < fabs(delta - tmp)) stack1[i].prevp--;
              }
              result =  ravg_store(2, i, stack1[i].prevp, 0, 0);
            }
            stack2[stackptr2 - 2] = result;
            stackptr2--;
            break;
          case RAVG:
            /* A NEGATIVE (or NaN) window has no running average: rejected as
             * del() rejects a negative delay above -- issue 2164. The figure it
             * gave was the running integral divided by the window, with no
             * word. With a constant window this is at p == first, before the
             * first y[p] store, so the destination column is not touched. A
             * window of 0 is left as it was. */
            tmp = stack2[stackptr2 - 1];
            if(!(tmp >= 0.0)) {
              dbg(1, "plot_raw_custom_data(): ravg() window must be >= 0 (got %g),"
                     " expression rejected\n", tmp);
              ravg_store(0, 0, 0, 0, 0.0); /* clear data */
              return -1;
            }
            if( p == first ) {
              result = 0;
              stack1[i].prevy = stack2[stackptr2 - 2];
              stack1[i].prev = 0;
              stack1[i].prevp = first;
            } else {
              result = stack1[i].prev + (x[p] - x[p - 1]) * (stack1[i].prevy + stack2[stackptr2 - 2]) * 0.5;
              stack1[i].prevy =  stack2[stackptr2 - 2];
              stack1[i].prev = result;
            }
            ravg_store(1, i, p, last, result);

            /* `< last`, as del()'s walk above: with a negative window the test
             * held past p, prevp reached last + 1 and ravg_store() read
             * arr[i][last + 1], one element past its my_calloc(last + 1). For a
             * window >= 0 the walk stops at prevp <= p <= last (the difference
             * is 0 at prevp == p), so no figure of a positive ravg() moves.
             * Issue 2164. */
            while(stack1[i].prevp < last && x[p] - x[stack1[i].prevp] > stack2[stackptr2 - 1]) {
              /* dbg(1, "%g  -->  %g\n", x[stack1[i].prevp], x[p]); */
              stack1[i].prevp++;
            }
            stack2[stackptr2 - 2] = (result - ravg_store(2, i, stack1[i].prevp, 0, 0)) / stack2[stackptr2 - 1];
            /* dbg(1, "result=%g ravg_store=%g\n", result,  ravg_store(2, i, stack1[i].prevp, 0, 0)); */
            stackptr2--;
            break;
          case MAX:
            stack2[stackptr2 - 2] = stack2[stackptr2 - 2] < stack2[stackptr2 - 1] ?
                                    stack2[stackptr2 - 1] :  stack2[stackptr2 - 2];
            stackptr2--;
            break;
          case MIN:
            stack2[stackptr2 - 2] = stack2[stackptr2 - 2] > stack2[stackptr2 - 1] ?
                                    stack2[stackptr2 - 1] :  stack2[stackptr2 - 2];
            stackptr2--;
            break;
          case POW:
            stack2[stackptr2 - 2] =  pow(stack2[stackptr2 - 2], stack2[stackptr2 - 1]);
            stackptr2--;
            break;
          case REAL:
            stack2[stackptr2 - 2] = stack2[stackptr2 - 2] * cos(stack2[stackptr2 - 1] * XSCH_PI / 180.);
            stackptr2--;
            break;
          case IMAG:
            stack2[stackptr2 - 2] = stack2[stackptr2 - 2] * sin(stack2[stackptr2 - 1] * XSCH_PI / 180.);
            stackptr2--;
            break;
          case ATAN2D:
            /* issue 2043: the inverse of re() and im(): the phase, in degrees,
             * of the value whose imaginary part is the first operand and whose
             * real part is the second (`im re atan2d()`, C's atan2(y, x)).
             * Zero for the value 0, as read_raw_data_block() writes the phase
             * column of an AC variable: atan2() answers pi for (0, -0.0). */
            /* an imaginary part of minus zero is zero: a negative real value is
             * at 180 degrees, never at -180 (atan2() answers -pi for (-0.0, -1)) */
            tmp = stack2[stackptr2 - 2];
            if(tmp == 0.0) tmp = 0.0;
            if(tmp == 0.0 && stack2[stackptr2 - 1] == 0.0) stack2[stackptr2 - 2] = 0.0;
            else stack2[stackptr2 - 2] = atan2(tmp, stack2[stackptr2 - 1]) * 180.0 / XSCH_PI;
            stackptr2--;
            break;
          case EXCH:
            tmp = stack2[stackptr2 - 2];
            stack2[stackptr2 - 2] = stack2[stackptr2 - 1];
            stack2[stackptr2 - 1] = tmp;
            break;
          default:
            break;
        } /* switch(...) */
      } /* if(stackptr2 > 1) */
      if(stackptr2 > 0) { /* 1 argument operators */
        switch(stack1[i].i) {
          case AVG:
            if( p == first ) {
              avg = stack2[stackptr2 - 1];
              stack1[i].prevy = stack2[stackptr2 - 1];
              stack1[i].prev = stack2[stackptr2 - 1];
            } else {
              if((x[p] != x[first])) {
                avg = stack1[i].prev * (x[p - 1] - x[first]) +
                    (x[p] - x[p - 1]) * (stack1[i].prevy + stack2[stackptr2 - 1]) * 0.5;
                avg /= (x[p] - x[first]);
              } else  {
                avg = stack1[i].prev;
              }
              stack1[i].prevy =  stack2[stackptr2 - 1];
              stack1[i].prev = avg;
            }
            stack2[stackptr2 - 1] =  avg;
            break;
          case DUP:
            stack2[stackptr2] =  stack2[stackptr2 - 1];
            stackptr2++;
            break;
          case INTEG:
            if( p == first ) {
              result = 0;
              stack1[i].prevy = stack2[stackptr2 - 1];
              stack1[i].prev = 0;
            } else {
              result = stack1[i].prev + (x[p] - x[p - 1]) * (stack1[i].prevy + stack2[stackptr2 - 1]) * 0.5;
              stack1[i].prevy =  stack2[stackptr2 - 1];
              stack1[i].prev = result;
            }
            stack2[stackptr2 - 1] =  result;
            break;
          case DERIV:
            if( p == first ) {
              result = 0;
              stack1[i].prevy = stack2[stackptr2 - 1];
              stack1[i].prev = 0;
            } else {
              if((x[p] != x[p - 1]))
                result =  (stack2[stackptr2 - 1] - stack1[i].prevy) / (x[p] - x[p - 1]);
              else
                result = stack1[i].prev;
              stack1[i].prevy = stack2[stackptr2 - 1] ;
              stack1[i].prev = result;
            }
            stack2[stackptr2 - 1] =  result;
            break;
          case DERIV0:
            if( p == first ) {
              result = 0;
              stack1[i].prevy = stack2[stackptr2 - 1];
              stack1[i].prev = 0;
            } else {
              if((sweepx[p] != sweepx[p - 1]))
                result =  (stack2[stackptr2 - 1] - stack1[i].prevy) / (sweepx[p] - sweepx[p - 1]);
              else
                result = stack1[i].prev;
              stack1[i].prevy = stack2[stackptr2 - 1] ;
              stack1[i].prev = result;
            }
            stack2[stackptr2 - 1] =  result;
            break;
          case DERIV2:
            if( p == first ) {
              result = 0;
              stack1[i].prevy = stack2[stackptr2 - 1];
              stack1[i].prev = 0;
            } else if(p == first + 1) {
              if((x[p] != x[p - 1]))
                result =  (stack2[stackptr2 - 1] - stack1[i].prevy) / (x[p] - x[p - 1]);
              else
                result = stack1[i].prev;
              stack1[i].prevprevy =  stack1[i].prevy;
              stack1[i].prevy = stack2[stackptr2 - 1] ;
              stack1[i].prev = result;
            } else {
              double a = x[p - 2] - x[p];
              double c = x[p - 1] - x[p];
              double b = a * a / 2.0;
              double d = c * c / 2.0;
              double b_on_d = b / d;
              double fa = stack1[i].prevprevy;
              double fb = stack1[i].prevy;
              double fc = stack2[stackptr2 - 1];
              if(a != 0.0)
                result = (fa - b_on_d * fb - (1 - b_on_d) * fc ) / (a - c * b_on_d);
              else
                result = stack1[i].prev;
              stack1[i].prevprevy =  stack1[i].prevy;
              stack1[i].prevy = stack2[stackptr2 - 1] ;
              stack1[i].prev = result;
            }
            stack2[stackptr2 - 1] =  result;
            break;
          case DERIV20:
            if( p == first ) {
              result = 0;
              stack1[i].prevy = stack2[stackptr2 - 1];
              stack1[i].prev = 0;
            } else if(p == first + 1) {
              if((sweepx[p] != sweepx[p - 1]))
                result =  (stack2[stackptr2 - 1] - stack1[i].prevy) / (sweepx[p] - sweepx[p - 1]);
              else
                result = stack1[i].prev;
              stack1[i].prevprevy =  stack1[i].prevy;
              stack1[i].prevy = stack2[stackptr2 - 1] ;
              stack1[i].prev = result;
            } else {
              double a = sweepx[p - 2] - sweepx[p];
              double c = sweepx[p - 1] - sweepx[p];
              double b = a * a / 2.0;
              double d = c * c / 2.0;
              double b_on_d = b / d;
              double fa = stack1[i].prevprevy;
              double fb = stack1[i].prevy;
              double fc = stack2[stackptr2 - 1];
              if(a != 0.0)
                result = (fa - b_on_d * fb - (1 - b_on_d) * fc ) / (a - c * b_on_d);
              else
                result = stack1[i].prev;
              stack1[i].prevprevy =  stack1[i].prevy;
              stack1[i].prevy = stack2[stackptr2 - 1] ;
              stack1[i].prev = result;
            }
            stack2[stackptr2 - 1] =  result;
            break;
          case PREV:
            if(p == first) {
              result = stack2[stackptr2 - 1];
            } else {
              result =  stack1[i].prev;
            }
            stack1[i].prev =  stack2[stackptr2 - 1];
            stack2[stackptr2 - 1] =  result;
            break;
          case CPH:
            if(p == first) {
              result = stack2[stackptr2 - 1];
            } else {
              double ph = stack2[stackptr2 - 1];
              double prev_ph = stack1[i].prev;
              result = ph - (360.) * floor((ph - prev_ph)/(360.) + 0.5);
            }
            stack1[i].prev =  result;
            stack2[stackptr2 - 1] =  result;
            break;
          case SQRT:
            stack2[stackptr2 - 1] =  sqrt(stack2[stackptr2 - 1]);
            break;
          case TANH:
            stack2[stackptr2 - 1] =  tanh(stack2[stackptr2 - 1]);
            break;
          case COSH:
            stack2[stackptr2 - 1] =  cosh(stack2[stackptr2 - 1]);
            break;
          case SINH:
            stack2[stackptr2 - 1] =  sinh(stack2[stackptr2 - 1]);
            break;
          case ATANH:
            tmp = stack2[stackptr2 - 1];
            tmp = 0.5 * log( (1 + tmp) / (1 - tmp) );
            stack2[stackptr2 - 1] =  tmp;
            break;
          case ACOSH:
            tmp = stack2[stackptr2 - 1];
            tmp = log(tmp + sqrt(tmp * tmp - 1));
            stack2[stackptr2 - 1] =  tmp;
            break;
          case ASINH:
            tmp = stack2[stackptr2 - 1];
            tmp = log(tmp + sqrt(tmp * tmp + 1));
            stack2[stackptr2 - 1] =  tmp;
            break;
          case TAN:
            stack2[stackptr2 - 1] =  tan(stack2[stackptr2 - 1]);
            break;
          case SIN:
            stack2[stackptr2 - 1] =  sin(stack2[stackptr2 - 1]);
            break;
          case COS:
            stack2[stackptr2 - 1] =  cos(stack2[stackptr2 - 1]);
            break;
          case ATAN:
            stack2[stackptr2 - 1] =  atan(stack2[stackptr2 - 1]);
            break;
          case ASIN:
            stack2[stackptr2 - 1] =  asin(stack2[stackptr2 - 1]);
            break;
          case ACOS:
            stack2[stackptr2 - 1] =  acos(stack2[stackptr2 - 1]);
            break;
          case ABS:
            stack2[stackptr2 - 1] =  fabs(stack2[stackptr2 - 1]);
            break;
          case EXP:
            stack2[stackptr2 - 1] =  exp(stack2[stackptr2 - 1]);
            break;
          case LN:
            stack2[stackptr2 - 1] =  mylog(stack2[stackptr2 - 1]);
            break;
          case LOG10:
            stack2[stackptr2 - 1] =  mylog10(stack2[stackptr2 - 1]);
            break;
          case DB20:
            stack2[stackptr2 - 1] =  20 * mylog10(stack2[stackptr2 - 1]);
            break;
          case SGN:
            stack2[stackptr2 - 1] = stack2[stackptr2 - 1] > 0.0 ? 1 :
                                    stack2[stackptr2 - 1] < 0.0 ? -1 : 0;
            break;
        } /* switch(...) */
      } /* if(stackptr2 > 0) */
    } /* for(i = 0; i < stackptr1; ++i) */
    y[p] = (SPICE_DATA)stack2[0];
  } /* for(p = first ...) */
  ravg_store(0, 0, 0, 0, 0.0); /* clear data */
  return xctx->raw->nvars;
}

double get_raw_value(int dataset, int idx, int point)
{
  int i, ofs;
  ofs = 0;
  if(xctx->raw == NULL) {
    dbg(0, "get_raw_value(): no spice raw file loaded\n");
    return 0.0;
  }
  if(dataset >= xctx->raw->datasets) {
    dbg(0, "get_raw_value(): dataset(%d) >= datasets(%d)\n", dataset,  xctx->raw->datasets);
  }
  if(xctx->raw && xctx->raw->values && dataset < xctx->raw->datasets) {
    /* ISSUE 0852: BOUND `point` FROM BELOW AS WELL AS FROM ABOVE.
     *
     * This used to be two arms -- `dataset == -1` testing `point < allpoints`
     * and `dataset >= 0` testing `ofs + point < allpoints` -- and NEITHER had a
     * lower bound. `allpoints` is a signed int (xschem.h), so there is no
     * unsigned wrap to save a negative index: on a ZERO-POINT database
     * `allpoints` is 0 and `-1 < 0` is TRUE, and the return dereferenced
     * values[idx][-1] on a column that my_realloc(id, ptr, 0) had already freed
     * and NULLed. That is a SIGSEGV, and a zero-point database is the ORDINARY
     * case, not a corner: ngspice writes `No. Points: 0` into the raw header
     * when a run STARTS and backfills the real count only when it ENDS, so for
     * the whole duration of every simulation the file on disk is a well-formed,
     * untruncated, zero-point raw. See issue 0836 for that mechanism.
     *
     * WHO SENDS A NEGATIVE POINT. raw_get_pos() below clamps its search window
     * to `lastpoint = npoints[dset] - 1`, which is -1 on an empty dataset, and
     * waves_callback() (callback.c) computes `npoints[dset] - 1` the same way
     * with no point-count test in its guard chain. raw_get_pos() now refuses an
     * empty dataset outright (see there), but this function is the shared root
     * and must be safe for EVERY caller, present and future -- callback.c's
     * site needs a GUI event to reach and is covered only from here.
     *
     * ONE GUARD, NOT TWO. The arms are merged so there is exactly one bound.
     * The old shape let a fix land on one `if` and not the other, and the
     * `dataset == -1` arm is not reachable with a negative point from any
     * `xschem raw ...` subcommand, so it could not have been pinned by a
     * behavioural test row. With `dataset >= 0` gating the offset walk, `ofs`
     * is 0 for `dataset == -1` exactly as before -- and for any `dataset < -1`
     * too, which is what the old `else` arm's zero-iteration loop produced.
     * Behaviour is bit-identical to the old code for every non-negative point.
     *
     * The shape matches the rest of the tree: draw.c spells
     * `if(point < 0 || point >= xctx->raw->allpoints) goto done;` and
     * scheduler.c's `xschem raw value` / `raw set` arms both spell
     * `point >= 0 && point < ...`. get_raw_value() was the outlier. */
    if(dataset >= 0) {
      for(i = 0; i < dataset; ++i) {
        ofs += xctx->raw->npoints[i];
      }
    }
    if(point >= 0 && ofs + point < xctx->raw->allpoints) {
      return xctx->raw->values[idx][ofs + point];
    }
  }
  return 0.0;
}
/* END SPICE RAWFILE ROUTINES */

/*
read an unknown xschem record usually like:
text {string} text {string}....
until a '\n' (outside the '{' '}' brackets)  or EOF is found.
within the brackets use load_ascii_string so escapes and string
newlines are correctly handled
*/
void read_record(int firstchar, FILE *fp, int dbg_level)
{
  int c;
  char *str = NULL;
  int unget = 1;

  if(firstchar == -1) {
     firstchar = fgetc(fp);
     unget = 0;
  }
  dbg(dbg_level, "SKIP RECORD\n");
  if(firstchar != '{') {
    dbg(dbg_level, "%c", firstchar);
  }
  while((c = fgetc(fp)) != EOF) {
    if (c=='\r') continue;
    if(c == '\n') {
      dbg(dbg_level, "\n");
      if(unget) ungetc(c, fp); /* so following read_line does not skip next line */
      break;
    }
    if(c == '{') {
      ungetc(c, fp);
      load_ascii_string(&str, fp);
      dbg(dbg_level, "{%s}", str ? str : "");
    } else {
      dbg(dbg_level, "%c", c);
    }
  }
  dbg(dbg_level,   "END SKIP RECORD\n");
  my_free(_ALLOC_ID_, &str);
}

/* skip line of text from file, stopping before '\n' or EOF */
/* return first portion of line if found or NULL if EOF */
char *read_line(FILE *fp, int dbg_level)
{
  char s[300];
  static char ret[300]; /* safe to keep even with multiple schematics */
  int first = 0, items;

  ret[0] = '\0';
  while((items = fscanf(fp, "%298[^\r\n]", s)) > 0) {
    if(!first) {
      dbg(dbg_level, "SKIPPING |");
      my_strncpy(ret, s, S(ret)); /* store beginning of line for return */
      first = 1;
    }
    dbg(dbg_level, "%s", s);
  }
  if(first) dbg(dbg_level, "|\n");
  return !first && items == EOF ? NULL : ret;
}

/* */

/* return "/<prefix><random string of random_size characters>"
 * example: "/xschem_undo_dj5hcG38T2"
 *
 * Issues 1706 and 1725. Two things made the names of every xschem started in one second
 * the same list, drawn from a handful of letters:
 *  - `charset` was a POINTER, so `sizeof(charset)-1` was the size of a pointer less one and
 *    only the first letters of the alphabet were ever drawn. It is an ARRAY now, and its
 *    size is the alphabet's.
 *  - the seed was the wall-clock second alone. tmpname_seed() mixes the process id in, so
 *    two processes alive in the same second never share a seed (both multipliers are odd,
 *    which keeps the map from process id to seed one-to-one for a given second).
 * The process id rather than mkdtemp(): one generator serves create_tmpdir() AND
 * open_tmpfile() (whose names carry a suffix, which mkstemp() cannot give), on Unix and on
 * Windows, and the names keep their shape. */
static unsigned int tmpname_seed(void)
{
  unsigned int t = (unsigned int) time(NULL);
  unsigned int p = (unsigned int) getpid();
  return (t * 1000003u) ^ (p * 2654435761u);
}

static const char *random_string(const char *prefix)
{
  static const char charset[]="abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
  static const int random_size=10;
  static char str[PATH_MAX]; /* safe even with multiple schematics, if immediately copied */
  size_t prefix_size, i;
  static unsigned short once=1; /* safe even with multiple schematics, set once and never changed */
  int idx;
  if(once) {
    srand(tmpname_seed());
    once=0;
  }
  prefix_size = strlen(prefix);
  str[0]='/';
  memcpy(str+1, prefix, prefix_size);
  for(i=prefix_size+1; i < prefix_size + random_size+1; ++i) {
    idx = rand() % (int)(sizeof(charset)-1);
    str[i] = charset[idx];
  }
  str[i] ='\0';
  return str;
}


/* */

/* try to create a tmp directory in XSCHEM_TMP_DIR */
/* XSCHEM_TMP_DIR/<prefix><trailing random chars> */
/* after 5 unsuccessfull attemps give up */
/* and return NULL */
/* */
const char *create_tmpdir(char *prefix)
{
  static char str[PATH_MAX]; /* safe even with multiple schematics if immediately copied */
  int i;
  struct stat buf;
  for(i=0; i<5; ++i) {
    my_snprintf(str, S(str), "%s%s", tclgetvar("XSCHEM_TMP_DIR"), random_string(prefix));
    if(stat(str, &buf) && !mkdir(str, 0700) ) { /* dir must not exist */
      dbg(1, "create_tmpdir(): created dir: %s\n", str);
      return str;
      break;
    }
    dbg(1, "create_tmpdir(): failed to create %s\n", str);
  }
  fprintf(errfp, "create_tmpdir(): failed to create %s, aborting\n", str);
  return NULL; /* failed to create random dir 5 times */
}

/* */

/* try to create a tmp file in $XSCHEM_TMP_DIR */
/* ${XSCHEM_TMP_DIR}/<prefix><trailing random chars> */
/* after 5 unsuccessfull attemps give up */
/* and return NULL */
/* */
FILE *open_tmpfile(char *prefix, char *suffix, char **filename)
{
  static char str[PATH_MAX]; /* safe even with multiple schematics, if immediately copied */
  int i;
  FILE *fd;
  struct stat buf;
  for(i=0; i<5; ++i) {
    my_snprintf(str, S(str), "%s%s%s", tclgetvar("XSCHEM_TMP_DIR"), random_string(prefix), suffix);
    *filename = str;
    if(stat(str, &buf) && (fd = fopen(str, "w")) ) { /* file must not exist */
      dbg(1, "open_tmpfile(): created file: %s\n", str);
      return fd;
      break;
    }
    dbg(1, "open_tmpfile(): failed to create %s\n", str);
  }
  fprintf(errfp, "open_tmpfile(): failed to create %s, aborting\n", str);
  return NULL; /* failed to create random filename 5 times */
}

void updatebbox(int count, xRect *boundbox, xRect *tmp)
{
 RECTORDER(tmp->x1, tmp->y1, tmp->x2, tmp->y2);
 /* dbg(1, "updatebbox(): count=%d, tmp = %g %g %g %g\n",
  *       count, tmp->x1, tmp->y1, tmp->x2, tmp->y2); */
 if(count==1)  *boundbox = *tmp;
 else
 {
  if(tmp->x1<boundbox->x1) boundbox->x1 = tmp->x1;
  if(tmp->x2>boundbox->x2) boundbox->x2 = tmp->x2;
  if(tmp->y1<boundbox->y1) boundbox->y1 = tmp->y1;
  if(tmp->y2>boundbox->y2) boundbox->y2 = tmp->y2;
 }
}

void save_ascii_string(const char *ptr, FILE *fd, int newline)
{
  int c;
  size_t len, strbuf_pos = 0;
  static char *strbuf = NULL; /* safe even with multiple schematics */
  static size_t strbuf_size=0; /* safe even with multiple schematics */

  if(ptr == NULL) {
    if( fd == NULL) { /* used to clear static data */
       my_free(_ALLOC_ID_, &strbuf);
       strbuf_size = 0;
       return;
    }
    if(newline) fputs("{}\n", fd);
    else fputs("{}", fd);
    return;
  }
  len = strlen(ptr) + CADCHUNKALLOC;
  if(strbuf_size < len ) my_realloc(_ALLOC_ID_, &strbuf, (strbuf_size = len));

  strbuf[strbuf_pos++] = '{';
  while( (c = *ptr++) ) {
    if(strbuf_pos > strbuf_size - 6) my_realloc(_ALLOC_ID_, &strbuf, (strbuf_size += CADCHUNKALLOC));
    if( c=='\\' || c=='{' || c=='}') strbuf[strbuf_pos++] = '\\';
    strbuf[strbuf_pos++] = (char)c;
  }
  strbuf[strbuf_pos++] = '}';
  if(newline) strbuf[strbuf_pos++] = '\n';
  strbuf[strbuf_pos] = '\0';
  fwrite(strbuf, 1, strbuf_pos, fd);
}

static void save_embedded_symbol(xSymbol *s, FILE *fd)
{
  int c, i, j;

  fprintf(fd, "v {xschem version=%s file_version=%s}\n", XSCHEM_VERSION, XSCHEM_FILE_VERSION);
  fprintf(fd, "K ");
  save_ascii_string(s->prop_ptr,fd, 1);
  fprintf(fd, "G {}\n");
  fprintf(fd, "V {}\n");
  fprintf(fd, "S {}\n");
  fprintf(fd, "E {}\n");
  for(c=0;c<cadlayers; ++c)
  {
   xLine *ptr;
   ptr=s->line[c];
   for(i=0;i<s->lines[c]; ++i)
   {
    fprintf(fd, "L %d %.16g %.16g %.16g %.16g ", c,ptr[i].x1, ptr[i].y1,ptr[i].x2,
     ptr[i].y2 );
    save_ascii_string(ptr[i].prop_ptr,fd, 1);
   }
  }
  for(c=0;c<cadlayers; ++c)
  {
   xRect *ptr;
   ptr=s->rect[c];
   for(i=0;i<s->rects[c]; ++i)
   {
    fprintf(fd, "B %d %.16g %.16g %.16g %.16g ", c,ptr[i].x1, ptr[i].y1,ptr[i].x2,
     ptr[i].y2);
    save_ascii_string(ptr[i].prop_ptr,fd, 1);
   }
  }
  for(c=0;c<cadlayers; ++c)
  {
   xArc *ptr;
   ptr=s->arc[c];
   for(i=0;i<s->arcs[c]; ++i)
   {
    fprintf(fd, "A %d %.16g %.16g %.16g %.16g %.16g ", c,ptr[i].x, ptr[i].y,ptr[i].r,
     ptr[i].a, ptr[i].b);
    save_ascii_string(ptr[i].prop_ptr,fd, 1);
   }
  }
  for(i=0;i<s->texts; ++i)
  {
   xText *ptr;
   ptr = s->text;
   fprintf(fd, "T ");
   save_ascii_string(ptr[i].txt_ptr,fd, 0);
   fprintf(fd, " %.16g %.16g %hd %hd %.16g %.16g ",
    ptr[i].x0, ptr[i].y0, ptr[i].rot, ptr[i].flip, ptr[i].xscale,
     ptr[i].yscale);
   save_ascii_string(ptr[i].prop_ptr,fd, 1);
  }
  for(c=0;c<cadlayers; ++c)
  {
   xPoly *ptr;
   ptr=s->poly[c];
   for(i=0;i<s->polygons[c]; ++i)
   {
    fprintf(fd, "P %d %d ", c,ptr[i].points);
    for(j=0;j<ptr[i].points; ++j) {
      fprintf(fd, "%.16g %.16g ", ptr[i].x[j], ptr[i].y[j]);
    }
    save_ascii_string(ptr[i].prop_ptr,fd, 1);
   }
  }
}

/* ISSUE 1956: WHAT IS IN HAND IS NOT WRITTEN BY A WRITE THAT LEAVES THE SHEET. "In hand" is what a
 * placement CREATED and has not yet put down: the new symbol, the new text, the new pin (ruled by
 * the user's side on 7 December 2026, after the first cut lost a block that rode along with a
 * text). They are already in the object arrays (the preview IS
 * the object, selected and dragged by move_objects()), so a write of the sheet at that moment took
 * them for edits: the way down wrote the autosave file afresh (descend_carry_check(), issues 1951,
 * 1952), and on the way back up the thing in hand stood on the sheet, put down, with no undo step.
 * What is in hand is known by identity: xctx->preview_sel[], stamped by stamp_placement_preview()
 * (select.c) at every arm; in_hand_begin() says when it may be read. The writers below
 * leave those objects out while backup_skip_in_hand is set, which only write_backup_leaving() does
 * (the way down, `xschem backup write`). The write after an edit (set_modify()) is NOT narrowed:
 * the click that puts the thing down declares its edit while the arm bit may still be set, and
 * that write must hold it. A wire or a shape being drawn and a move or a copy under way are not in
 * the arrays (or stand at their old place) until their END, so no write ever held them. A PASTE in
 * hand is the user's own material and is written (in_hand_begin()). */
static int backup_skip_in_hand = 0;
static unsigned int in_hand_lo = 0, in_hand_hi = 0;

static int skip_in_hand(unsigned short type, unsigned int id)
{
  int i;
  unsigned int base;
  if(!backup_skip_in_hand || !id || id < in_hand_lo || id > in_hand_hi) return 0;
  /* SECOND PASS: ONLY WHAT THE PLACEMENT CREATED. The stamp is the whole selection: at the `t`
   * key (and the context menu's Insert text, the screen grab) the user's selection rides along
   * with the thing in hand, and the first cut left those objects out of the file: a block
   * selected before `t` was gone after the way down and up. An object that was on the sheet
   * before the placement started has an id at or below the creator's note (xschem.h,
   * preview_new_*) and is never left out, whatever is selected. */
  switch(type) {
    case ELEMENT: base = xctx->preview_new_inst; break;
    case xTEXT:   base = xctx->preview_new_text; break;
    case WIRE:    base = xctx->preview_new_wire; break;
    default:      base = xctx->preview_new_gfx;  break;
  }
  if(id <= base) return 0;
  for(i = 0; i < xctx->preview_sel_n; ++i) {
    if(xctx->preview_sel[i].id == id && xctx->preview_sel[i].type == type) return 1;
  }
  return 0;
}

static void in_hand_begin(void)
{
  int i;
  backup_skip_in_hand = 0;
  if(xctx->preview_sel_n <= 0 || !xctx->preview_sel) return;
  /* no creator's note for this stamp: nothing of it was made by a placement. That is the paste
   * (and a graph, an image, a screen grab). A PASTE IN HAND IS THE USER'S OWN MATERIAL, a cut
   * block lives only there: it is written, at every door, as before issues 1951 and 1952. */
  if(!xctx->preview_new_valid) return;
  /* ISSUE 2005: A COPY IN HAND IS LEFT OUT TOO, AS A TEXT IN HAND IS. merge_file() (paste.c) takes
   * the creator's note before it loads, so the stamp of a paste names what the paste brought, and
   * STARTMERGE is its arm bit. Before, a paste had no note and was written at every door (issue
   * 1956's third rule): the way down and back put the copy on the sheet, put down. A paste that
   * is the CUT of this sheet still takes no note (merge_file()) and is written as before: the
   * block lives nowhere else. */
  if(!(xctx->ui_state & (START_SYMPIN | PLACE_SYMBOL | PLACE_TEXT | STARTMERGE))) {
    /* NO ARM BIT, AND STILL NEVER PUT DOWN (found in the user's form: `e` there brings the
     * dialog `Descend into ...`, and its road, hi_descend_current in src/xschem.tcl, unselects
     * everything before it selects the instance to go down into; unselect_all() zeroes ui_state
     * wholesale, so the symbol in hand is left on the sheet with no bit to say what it is). The
     * stamp still names it: a click that puts a thing down clears the stamp. It is left out
     * only while no edit was declared since it was taken in hand (xctx->preview_modify_seq):
     * after one, that edit's write holds it and it is the document's. */
    if(xctx->preview_modify_seq != xctx->modify_seq) return;
  }
  in_hand_lo = in_hand_hi = xctx->preview_sel[0].id;
  for(i = 1; i < xctx->preview_sel_n; ++i) {
    if(xctx->preview_sel[i].id < in_hand_lo) in_hand_lo = xctx->preview_sel[i].id;
    if(xctx->preview_sel[i].id > in_hand_hi) in_hand_hi = xctx->preview_sel[i].id;
  }
  backup_skip_in_hand = 1;
}

static void save_inst(FILE *fd, int select_only)
{
 int i, oldversion;
 xInstance *inst;
 char *tmp = NULL;
 int *embedded_saved = NULL;

 dbg(1, "save_inst(): saving instances\n");
 inst=xctx->inst;
 oldversion = !strcmp(xctx->file_version, "1.0");
 embedded_saved = my_calloc(_ALLOC_ID_, xctx->symbols, sizeof(int));
 for(i=0;i<xctx->instances; ++i)
 {
  int ptr = inst[i].ptr;
  dbg(1, "save_inst() %s: instance %d, name=%s\n", xctx->current_name, i, inst[i].name);
  if(ptr == -1) {
    dbg(0, "save_inst(): WARNING: inst %d .ptr = -1 ... current_name=%s\n", i, xctx->current_name);
  }
  if (select_only && inst[i].sel != SELECTED) continue;
  if (skip_in_hand(ELEMENT, inst[i].id)) continue; /* issue 1956: not what is in hand */
  if(ptr >=0) xctx->sym[ptr].flags &=~EMBEDDED;
  fputs("C ", fd);
  if(oldversion) {
    my_strdup2(_ALLOC_ID_, &tmp, add_ext(inst[i].name, ".sym"));
    save_ascii_string(tmp, fd, 0);
    my_free(_ALLOC_ID_, &tmp);
  } else {
    save_ascii_string(inst[i].name, fd, 0);
  }
  fprintf(fd, " %.16g %.16g %hd %hd ",inst[i].x0, inst[i].y0, inst[i].rot, inst[i].flip );
  save_ascii_string(inst[i].prop_ptr,fd, 1);
  if(ptr >= 0 && embedded_saved && !embedded_saved[ptr] && inst[i].embed) {
    embedded_saved[ptr] = 1;
    fprintf(fd, "[\n");
    save_embedded_symbol( xctx->sym+ptr, fd);
    fprintf(fd, "]\n");
    xctx->sym[ptr].flags |= EMBEDDED;
  }
 }
 my_free(_ALLOC_ID_, &embedded_saved);
}

/* Coalesce split wire segments back to their minimal form only when writing the PERSISTENT
 * .sch artifact (save_schematic sets this around write_xschem_file). It stays 0 for undo/redo
 * snapshots (push_undo) and autosave ~ backups (write_backup), which must preserve the EXACT
 * in-memory segmented array so an undo/restore round-trips bit-for-bit (W4 must not collapse
 * the user's clickable segments on undo). See doc/claude/specs/wire_segment_splitting.md (W4). */
static int coalesce_wires_on_save = 0;

static void save_wire(FILE *fd, int select_only)
{
 int i, nw;
 xWire *ptr, *coalesced = NULL;

 ptr = xctx->wire;
 nw = xctx->wires;
 /* D1 / W4: on a persistent full save with wire auto-splitting active, write the COALESCED
  * (byte-stable) form -- re-join the in-memory inter-attachment segments on a PRIVATE scratch
  * copy so the on-disk .sch matches the pre-split single record, WITHOUT disturbing the live
  * segmented array (the user keeps clickable segments after saving). Gated on
  * coalesce_wires_on_save (persistent .sch only, NOT undo/autosave -- see above) AND
  * autotrim_wires: default-mode saves stay verbatim (a default user's deliberately abutting
  * collinear wires must not be silently merged). Never on select_only (clipboard/paste keeps
  * exactly what is selected). See doc/claude/specs/wire_segment_splitting.md (section 6.3).
  * The scratch copy is shallow: prop_ptr/node are borrowed from xctx->wire[] and only READ
  * (save_ascii_string) / geometry-rewritten (merge_collinear_wires), so freeing the array is
  * enough -- the borrowed strings stay owned by xctx->wire[]. */
 if(!select_only && coalesce_wires_on_save && xctx->wires > 1 && tclgetboolvar("autotrim_wires")) {
   coalesced = my_malloc(_ALLOC_ID_, xctx->wires * sizeof(xWire));
   memcpy(coalesced, xctx->wire, xctx->wires * sizeof(xWire));
   nw = merge_collinear_wires(coalesced, xctx->wires, 1 /* pin-blind */);
   ptr = coalesced;
 }
 for(i=0;i<nw; ++i)
 {
   if (select_only && ptr[i].sel != SELECTED) continue;
   if (skip_in_hand(WIRE, ptr[i].id)) continue; /* issue 1956: not what is in hand */
  fprintf(fd, "N %.16g %.16g %.16g %.16g ",ptr[i].x1, ptr[i].y1, ptr[i].x2,
     ptr[i].y2);
  save_ascii_string(ptr[i].prop_ptr,fd, 1);
 }
 if(coalesced) my_free(_ALLOC_ID_, &coalesced);
}

static void save_text(FILE *fd, int select_only)
{
 int i;
 xText *ptr;
 ptr=xctx->text;
 for(i=0;i<xctx->texts; ++i)
 {
   if (select_only && ptr[i].sel != SELECTED) continue;
   if (skip_in_hand(xTEXT, ptr[i].id)) continue; /* issue 1956: not what is in hand */
   if (ptr[i].owner_pin_id) continue; /* P1 S3: synthesized pin-name views never persist */
  fprintf(fd, "T ");
  save_ascii_string(ptr[i].txt_ptr,fd, 0);
  fprintf(fd, " %.16g %.16g %hd %hd %.16g %.16g ",
   ptr[i].x0, ptr[i].y0, ptr[i].rot, ptr[i].flip, ptr[i].xscale,
    ptr[i].yscale);
  save_ascii_string(ptr[i].prop_ptr,fd, 1);
 }
}

static void save_polygon(FILE *fd, int select_only)
{
    int c, i, j;
    xPoly *ptr;
    for(c=0;c<cadlayers; ++c)
    {
     ptr=xctx->poly[c];
     for(i=0;i<xctx->polygons[c]; ++i)
     {
       if (select_only && ptr[i].sel != SELECTED) continue;
       if (skip_in_hand(POLYGON, ptr[i].id)) continue; /* issue 1956: not what is in hand */
      fprintf(fd, "P %d %d ", c,ptr[i].points);
      for(j=0;j<ptr[i].points; ++j) {
        fprintf(fd, "%.16g %.16g ", ptr[i].x[j], ptr[i].y[j]);
      }
      save_ascii_string(ptr[i].prop_ptr,fd, 1);
     }
    }
}

static void save_arc(FILE *fd, int select_only)
{
    int c, i;
    xArc *ptr;
    for(c=0;c<cadlayers; ++c)
    {
     ptr=xctx->arc[c];
     for(i=0;i<xctx->arcs[c]; ++i)
     {
       if (select_only && ptr[i].sel != SELECTED) continue;
       if (skip_in_hand(ARC, ptr[i].id)) continue; /* issue 1956: not what is in hand */
      fprintf(fd, "A %d %.16g %.16g %.16g %.16g %.16g ", c,ptr[i].x, ptr[i].y,ptr[i].r,
       ptr[i].a, ptr[i].b);
      save_ascii_string(ptr[i].prop_ptr,fd, 1);
     }
    }
}

static void save_box(FILE *fd, int select_only)
{
    int c, i;
    xRect *ptr;
    for(c=0;c<cadlayers; ++c)
    {
     ptr=xctx->rect[c];
     for(i=0;i<xctx->rects[c]; ++i)
     {
       if (select_only && ptr[i].sel != SELECTED) continue;
       if (skip_in_hand(xRECT, ptr[i].id)) continue; /* issue 1956: not what is in hand */
      fprintf(fd, "B %d %.16g %.16g %.16g %.16g ", c,ptr[i].x1, ptr[i].y1,ptr[i].x2,
       ptr[i].y2);
      save_ascii_string(ptr[i].prop_ptr,fd, 1);
     }
    }
}

static void save_line(FILE *fd, int select_only)
{
    int c, i;
    xLine *ptr;
    for(c=0;c<cadlayers; ++c)
    {
     ptr=xctx->line[c];
     for(i=0;i<xctx->lines[c]; ++i)
     {
       if (select_only && ptr[i].sel != SELECTED) continue;
       if (skip_in_hand(LINE, ptr[i].id)) continue; /* issue 1956: not what is in hand */
      fprintf(fd, "L %d %.16g %.16g %.16g %.16g ", c,ptr[i].x1, ptr[i].y1,ptr[i].x2,
       ptr[i].y2 );
      save_ascii_string(ptr[i].prop_ptr,fd, 1);
     }
    }
}

static void write_xschem_file(FILE *fd)
{
  size_t ty=0;
  char *tmpstring = NULL;
  size_t tmpstring_size;
  char *header_ptr = xctx->header_text ? xctx->header_text : "";
  tmpstring_size = strlen(header_ptr) + 100;
  tmpstring = my_malloc(_ALLOC_ID_, tmpstring_size);
  if(xctx->header_text && xctx->header_text[0]) {
    my_snprintf(tmpstring, tmpstring_size, "xschem version=%s file_version=%s\n%s",
        XSCHEM_VERSION, XSCHEM_FILE_VERSION, header_ptr);
  } else {
    my_snprintf(tmpstring, tmpstring_size, "xschem version=%s file_version=%s",
        XSCHEM_VERSION, XSCHEM_FILE_VERSION);
  }
  fprintf(fd, "v ");
  save_ascii_string(tmpstring, fd, 1);
  my_free(_ALLOC_ID_, &tmpstring);

  if(xctx->schvhdlprop && !xctx->schsymbolprop) {
    get_tok_value(xctx->schvhdlprop,"type",0);
    ty = xctx->tok_size;
    if(ty && !strcmp(xctx->sch[xctx->currsch] + strlen(xctx->sch[xctx->currsch]) - 4,".sym") ) {
      fprintf(fd, "G {}\nK ");
      save_ascii_string(xctx->schvhdlprop,fd, 1);
    } else {
      fprintf(fd, "G ");
      save_ascii_string(xctx->schvhdlprop,fd, 1);
      fprintf(fd, "K ");
      save_ascii_string(xctx->schsymbolprop,fd, 1);
    }
  } else {
    fprintf(fd, "G ");
    save_ascii_string(xctx->schvhdlprop,fd, 1);
    fprintf(fd, "K ");
    save_ascii_string(xctx->schsymbolprop,fd, 1);
  }

  fprintf(fd, "V ");
  save_ascii_string(xctx->schverilogprop,fd, 1);

  fprintf(fd, "S ");
  save_ascii_string(xctx->schprop,fd, 1);

  fprintf(fd, "F ");
  save_ascii_string(xctx->schspectreprop,fd, 1);

  fprintf(fd, "E ");
  save_ascii_string(xctx->schtedaxprop,fd, 1);

  save_line(fd, 0);
  save_box(fd, 0);
  save_arc(fd, 0);
  save_polygon(fd, 0);
  save_text(fd, 0);
  save_wire(fd, 0);
  save_inst(fd, 0);
}

/* issue 1817: write the sheet as it is in memory, split wires and all (as the autosave does, and as a
 * save does not), and touch nothing else: not the backup, the flags, the timestamps or the EMBEDDED
 * marks save_inst() rewrites. 0 = it could not be written. */
int write_sheet_copy(const char *fname)
{
  FILE *fd;
  int i, err, *flags;

  if(!(fd = fopen(fname, "w"))) return 0;
  flags = my_malloc(_ALLOC_ID_, (xctx->symbols + 1) * sizeof(int));
  for(i = 0; i < xctx->symbols; i++) flags[i] = xctx->sym[i].flags & EMBEDDED;
  write_xschem_file(fd);
  for(i = 0; i < xctx->symbols; i++)
    xctx->sym[i].flags = (xctx->sym[i].flags & ~EMBEDDED) | flags[i];
  my_free(_ALLOC_ID_, &flags);
  err = ferror(fd);
  if(fclose(fd)) err = 1;
  return !err;
}

static void load_text(FILE *fd)
{
  int i;
  dbg(3, "load_text(): start\n");
  check_text_storage();
  i=xctx->texts;
  xctx->text[i].txt_ptr=NULL;
  load_ascii_string(&xctx->text[i].txt_ptr,fd);
  if(fscanf(fd, "%lf %lf %hd %hd %lf %lf ",
    &xctx->text[i].x0, &xctx->text[i].y0, &xctx->text[i].rot,
    &xctx->text[i].flip, &xctx->text[i].xscale,
    &xctx->text[i].yscale)<6) {
    fprintf(errfp,"WARNING:  missing fields for TEXT object, ignoring\n");
    read_line(fd, 0);
    return;
  }
  xctx->text[i].prop_ptr=NULL;
  xctx->text[i].font=NULL;
  xctx->text[i].floater_instname=NULL;
  xctx->text[i].floater_ptr=NULL;
  xctx->text[i].sel=0;
  xctx->text[i].owner_pin_id=0; /* loaded texts are real, never synthesized pin views */
  load_ascii_string(&xctx->text[i].prop_ptr,fd);
  set_text_flags(&xctx->text[i]);
  text_register(i);
}

static void load_wire(FILE *fd)
{
    double x1, y1, x2, y2;
    char *prop = NULL;

    dbg(3, "load_wire(): start\n");
    if(fscanf(fd, "%lf %lf %lf %lf", &x1, &y1, &x2, &y2 )<4) {
      fprintf(errfp,"WARNING:  missing fields for WIRE object, ignoring\n");
      read_line(fd, 0);
      return;
    }
    load_ascii_string( &prop, fd);
    ORDER(x1, y1, x2, y2);
    wire_store(-1, x1, y1, x2, y2, 0, prop); /* funnel birth door, census B2 */
    my_free(_ALLOC_ID_, &prop);
}

static void load_inst(int k, FILE *fd)
{
    int i;
    char *prop_ptr=NULL;
    char name[PATH_MAX];
    char *tmp = NULL;

    i=xctx->instances;
    check_inst_storage();
    load_ascii_string(&tmp, fd);
    if(!tmp) return;
    my_strncpy(name, tmp, S(name));
    dbg(1, "load_inst(): 1: name=%s\n", name);
    if(!strcmp(xctx->file_version,"1.0") ) {
      my_strncpy(name, add_ext(name, ".sym"), S(name));
    }
    xctx->inst[i].name=NULL;
    /* avoid as much as possible calls to rel_sym_path (slow) */
    #ifdef __unix__
    if(name[0] == '/') my_strdup2(_ALLOC_ID_, &xctx->inst[i].name, rel_sym_path(name));
    else my_strdup2(_ALLOC_ID_, &xctx->inst[i].name, name);
    #else
    if(isupper(name[0]) && name[1] == ':' && name[1] == '/') my_strdup2(_ALLOC_ID_, &xctx->inst[i].name, rel_sym_path(name));
    else my_strdup2(_ALLOC_ID_, &xctx->inst[i].name, name);
    #endif
    my_free(_ALLOC_ID_, &tmp);
    if(fscanf(fd, "%lf %lf %hd %hd", &xctx->inst[i].x0, &xctx->inst[i].y0,
       &xctx->inst[i].rot, &xctx->inst[i].flip) < 4) {
      fprintf(errfp,"WARNING: missing fields for INSTANCE object, ignoring.\n");
      read_line(fd, 0);
    } else {
      xctx->inst[i].color=-10000;
      xctx->inst[i].sel=0;
      xctx->inst[i].ptr=-1; /*04112003 was 0 */
      xctx->inst[i].instname=NULL;
      xctx->inst[i].prop_ptr=NULL;
      xctx->inst[i].lab=NULL; /* assigned in link_symbols_to_instances */
      xctx->inst[i].node=NULL;
      xctx->inst[i].pin_sel=NULL;     /* transient pin selection, not loaded; realloc'd
                                       * slots are not zeroed (pin_selection.md) */
      xctx->inst[i].pin_sel_size=0;
      load_ascii_string(&prop_ptr,fd);
      my_strdup(_ALLOC_ID_, &xctx->inst[i].prop_ptr, prop_ptr);

      set_inst_flags(&xctx->inst[i]);
      dbg(2, "load_inst(): n=%d name=%s prop=%s\n", i, xctx->inst[i].name? xctx->inst[i].name:"<NULL>",
               xctx->inst[i].prop_ptr? xctx->inst[i].prop_ptr:"<NULL>");
      inst_register(i);
    }
    my_free(_ALLOC_ID_, &prop_ptr);
}

static void load_polygon(FILE *fd)
{
    const char *fill_ptr;
    int i,c, j, points;
    xPoly *ptr;
    const char *dash;

    dbg(3, "load_polygon(): start\n");
    if(fscanf(fd, "%d %d",&c, &points)<2) {
      fprintf(errfp,"WARNING: missing fields for POLYGON object, ignoring.\n");
      read_line(fd, 0);
      return;
    }
    if(c<0 || c>=cadlayers) {
      fprintf(errfp,"WARNING: wrong layer number for POLYGON object, ignoring.\n");
      read_line(fd, 0);
      return;
    }
    check_polygon_storage(c);
    i=xctx->polygons[c];
    ptr=xctx->poly[c];
    ptr[i].x=NULL;
    ptr[i].y=NULL;
    ptr[i].selected_point=NULL;
    ptr[i].prop_ptr=NULL;
    ptr[i].x = my_calloc(_ALLOC_ID_, points, sizeof(double));
    ptr[i].y = my_calloc(_ALLOC_ID_, points, sizeof(double));
    ptr[i].selected_point= my_calloc(_ALLOC_ID_, points, sizeof(unsigned short));
    ptr[i].points=points;
    ptr[i].sel=0;
    for(j=0;j<points; ++j) {
      if(fscanf(fd, "%lf %lf ",&(ptr[i].x[j]), &(ptr[i].y[j]))<2) {
        fprintf(errfp,"WARNING: missing fields for POLYGON points, ignoring.\n");
        my_free(_ALLOC_ID_, &ptr[i].x);
        my_free(_ALLOC_ID_, &ptr[i].y);
        my_free(_ALLOC_ID_, &ptr[i].selected_point);
        read_line(fd, 0);
        return;
      }
    }
    load_ascii_string( &ptr[i].prop_ptr, fd);
    fill_ptr = get_tok_value(ptr[i].prop_ptr,"fill",0);
    if( !strcmp(fill_ptr, "full") )
      ptr[i].fill = 2; /* bit 1: solid fill (not stippled) */
    else if( !strboolcmp(fill_ptr, "true") )
      ptr[i].fill = 1;
    else
      ptr[i].fill = 0;
    dash = get_tok_value(ptr[i].prop_ptr,"dash",0);
    if(strcmp(dash, "")) {
      int d = atoi(dash);
      ptr[i].dash = (short)(d >= 0 ? d : 0);
    } else {
      ptr[i].dash = 0;
    }
    ptr[i].bus = get_attr_val(get_tok_value(ptr[i].prop_ptr, "bus", 0));
    gfx_register(POLYGON, c, i);
}

static void load_arc(FILE *fd)
{
    int n,i,c;
    xArc *ptr;
    const char *dash, *fill_ptr;

    dbg(3, "load_arc(): start\n");
    n = fscanf(fd, "%d",&c);
    if(n != 1 || c < 0 || c >= cadlayers) {
      fprintf(errfp,"WARNING: wrong or missing layer number for ARC object, ignoring.\n");
      read_line(fd, 0);
      return;
    }
    check_arc_storage(c);
    i=xctx->arcs[c];
    ptr=xctx->arc[c];
    if(fscanf(fd, "%lf %lf %lf %lf %lf ",&ptr[i].x, &ptr[i].y,
           &ptr[i].r, &ptr[i].a, &ptr[i].b) < 5) {
      fprintf(errfp,"WARNING:  missing fields for ARC object, ignoring\n");
      read_line(fd, 0);
      return;
    }
    ptr[i].prop_ptr=NULL;
    ptr[i].sel=0;
    load_ascii_string(&ptr[i].prop_ptr, fd);

    fill_ptr = get_tok_value(ptr[i].prop_ptr,"fill",0);
    if( !strcmp(fill_ptr, "full") )
      ptr[i].fill = 2; /* bit 1: solid fill (not stippled) */
    else if( !strboolcmp(fill_ptr, "true") )
      ptr[i].fill = 1;
    else
      ptr[i].fill = 0;
    dash = get_tok_value(ptr[i].prop_ptr,"dash",0);
    if(strcmp(dash, "")) {
      int d = atoi(dash);
      ptr[i].dash = (short)(d >= 0 ? d : 0);
    } else {
      ptr[i].dash = 0;
    }
    ptr[i].bus = get_attr_val(get_tok_value(ptr[i].prop_ptr, "bus", 0));
    gfx_register(ARC, c, i);
}

static void load_box(FILE *fd)
{
    int i,n,c;
    xRect *ptr;
    const char *attr, *fill_ptr;

    dbg(3, "load_box(): start\n");
    n = fscanf(fd, "%d",&c);
    if(n != 1 || c < 0 || c >= cadlayers) {
      fprintf(errfp,"WARNING: wrong or missing layer number for xRECT object, ignoring.\n");
      read_line(fd, 0);
      return;
    }
    check_box_storage(c);
    i=xctx->rects[c];
    ptr=xctx->rect[c];
    if(fscanf(fd, "%lf %lf %lf %lf ",&ptr[i].x1, &ptr[i].y1,
       &ptr[i].x2, &ptr[i].y2) < 4) {
      fprintf(errfp,"WARNING:  missing fields for xRECT object, ignoring\n");
      read_line(fd, 0);
      return;
    }
    RECTORDER(ptr[i].x1, ptr[i].y1, ptr[i].x2, ptr[i].y2);
    ptr[i].extraptr=NULL;
    ptr[i].prop_ptr=NULL;
    ptr[i].sel=0;
    load_ascii_string( &ptr[i].prop_ptr, fd);
    ptr[i].bus = get_attr_val(get_tok_value(ptr[i].prop_ptr, "bus", 0));
    fill_ptr = get_tok_value(ptr[i].prop_ptr,"fill",0);
    if( !strcmp(fill_ptr, "full") )
      ptr[i].fill = 2;
    else if( !strboolcmp(fill_ptr, "false") )
      ptr[i].fill = 0;
    else
      ptr[i].fill = 1;
    attr = get_tok_value(ptr[i].prop_ptr,"dash",0);
    if(strcmp(attr, "")) {
      int d = atoi(attr);
      ptr[i].dash = (short)(d >= 0 ? d : 0);
    } else {
      ptr[i].dash = 0;
    }

    attr = get_tok_value(ptr[i].prop_ptr,"ellipse",0);
    if(strcmp(attr, "")) {
      int a;
      int b;
      if(sscanf(attr, "%d%*[ ,]%d", &a, &b) != 2) {
        a = 0;
        b = 360;
      }
      ptr[i].ellipse_a = a;
      ptr[i].ellipse_b = b;
    } else {
      ptr[i].ellipse_a = -1;
      ptr[i].ellipse_b = -1;
    }

    set_rect_flags(&xctx->rect[c][i]); /* set cached .flags bitmask from on attributes */
    gfx_register(xRECT, c, i);
}

static void load_line(FILE *fd)
{
    int i,n, c;
    xLine *ptr;
    const char *dash;

    dbg(3, "load_line(): start\n");
    n = fscanf(fd, "%d",&c);
    if(n != 1 || c < 0 || c >= cadlayers) {
      fprintf(errfp,"WARNING: Wrong or missing layer number for LINE object, ignoring\n");
      read_line(fd, 0);
      return;
    }
    check_line_storage(c);
    i=xctx->lines[c];
    ptr=xctx->line[c];
    if(fscanf(fd, "%lf %lf %lf %lf ",&ptr[i].x1, &ptr[i].y1, &ptr[i].x2, &ptr[i].y2) < 4) {
      fprintf(errfp,"WARNING:  missing fields for LINE object, ignoring\n");
      read_line(fd, 0);
      return;
    }
    ORDER(ptr[i].x1, ptr[i].y1, ptr[i].x2, ptr[i].y2);
    ptr[i].prop_ptr=NULL;
    ptr[i].sel=0;
    load_ascii_string( &ptr[i].prop_ptr, fd);
    ptr[i].bus = get_attr_val(get_tok_value(ptr[i].prop_ptr, "bus", 0));
    dash = get_tok_value(ptr[i].prop_ptr,"dash",0);
    if(strcmp(dash, "")) {
      int d = atoi(dash);
      ptr[i].dash = (short)(d >= 0 ? d : 0);
    } else {
      ptr[i].dash = 0;
    }
    gfx_register(LINE, c, i);
}

static void read_xschem_file(FILE *fd)
{
  int i, found, endfile;
  char name_embedded[PATH_MAX];
  char tag[1];
  int inst_cnt;
  size_t ty=0;
  char *ptr = NULL, *ptr2;

  dbg(2, "read_xschem_file(): start\n");
  inst_cnt = endfile = 0;
  xctx->file_version[0] = '\0';
  while(!endfile)
  {
    if(fscanf(fd," %c",tag)==EOF) break; /* space before %c --> eat white space */
    switch(tag[0])
    {
     case 'v':
      load_ascii_string(&xctx->version_string, fd);
      if(xctx->version_string) {
        my_snprintf(xctx->file_version, S(xctx->file_version), "%s",
                    get_tok_value(xctx->version_string, "file_version", 0));


        if((ptr2 = strstr(xctx->version_string, "xschem")) && (ptr2 - xctx->version_string < 50)) {
          my_strdup2(_ALLOC_ID_, &ptr, subst_token(xctx->version_string, "xschem", NULL));
        }
        my_strdup2(_ALLOC_ID_, &ptr, subst_token(ptr, "version", NULL));
        my_strdup2(_ALLOC_ID_, &ptr, subst_token(ptr, "file_version", NULL));

        ptr2 = ptr;
        while(*ptr2 == ' ' || *ptr2 =='\t') ptr2++; /* strip leading spaces */
        if(*ptr2 == '\n') ptr2++; /* strip leading newline */
        my_strdup2(_ALLOC_ID_, &xctx->header_text, ptr2);
        my_free(_ALLOC_ID_,&ptr);
      }
      dbg(1, "read_xschem_file(): file_version=%s\n", xctx->file_version);
      break;
     case '#':
      read_line(fd, 1);
      break;
     case 'F': /* spectre global attribute */
      load_ascii_string(&xctx->schspectreprop,fd);
      break;
     case 'E':
      load_ascii_string(&xctx->schtedaxprop,fd);
      break;
     case 'S':
      load_ascii_string(&xctx->schprop,fd);
      break;
     case 'V':
      load_ascii_string(&xctx->schverilogprop,fd);
      break;
     case 'K':
      load_ascii_string(&xctx->schsymbolprop,fd);
      break;
     case 'G':
      load_ascii_string(&xctx->schvhdlprop,fd);
      break;
     case 'L':
      load_line(fd);
      break;
     case 'P':
      load_polygon(fd);
      break;
     case 'A':
      load_arc(fd);
      break;
     case 'B':
      load_box(fd);
      break;
     case 'T':
      load_text(fd);
      break;
     case 'N':
      load_wire(fd);
      break;
     case 'C':
      load_inst(inst_cnt++, fd);
      break;
     case '[':
      found=0;
      /* upstream e29af39c6: an embedded symbol block with no preceding instance
       * indexed inst[-1]. Upstream skips only the '[' line, which would load the
       * block's own v/K/... records into THIS schematic; here the orphan block
       * goes through the same whole-block skip loop below as an unnamed one. */
      if(xctx->instances <= 0) {
        dbg(0, "read_xschem_file(): embedded symbol block with no preceding instance; skipping\n");
      } else {
        my_strdup(_ALLOC_ID_, &xctx->inst[xctx->instances-1].prop_ptr,
                  subst_token(xctx->inst[xctx->instances-1].prop_ptr, "embed", "true"));
      }
      if(xctx->instances > 0 && xctx->inst[xctx->instances-1].name) {
        my_snprintf(name_embedded, S(name_embedded), "%s/.xschem_embedded_%d_%s",
                    tclgetvar("XSCHEM_TMP_DIR"), getpid(), get_cell_w_ext(xctx->inst[xctx->instances-1].name, 0));
        for(i=0;i<xctx->symbols; ++i)
        {
         dbg(1, "read_xschem_file(): sym[i].name=%s, name_embedded=%s\n", xctx->sym[i].name, name_embedded);
         dbg(1, "read_xschem_file(): inst[instances-1].name=%s\n", xctx->inst[xctx->instances-1].name);
         /* symbol has already been loaded: skip [..] */
         if(!xctx->x_strcmp(xctx->sym[i].name, xctx->inst[xctx->instances-1].name)) {
           found=1; break;
         }
         /* if loading file coming back from embedded symbol delete temporary file */
         /* symbol from this temp file has already been loaded in go_back() */
         if(!xctx->x_strcmp(name_embedded, xctx->sym[i].name)) {
           my_strdup2(_ALLOC_ID_, &xctx->sym[i].name, xctx->inst[xctx->instances-1].name);
           xunlink(name_embedded);
           found=1;break;
         }
        }
        read_line(fd, 0); /* skip garbage after '[' */
        if(!found) {
          load_sym_def(xctx->inst[xctx->instances-1].name, fd);
          found = 2;
        }
      }
      if(found != 2) {
        char *str;
        int n;
        while(1) { /* skip embedded [ ... ] */
          str = read_line(fd, 1);
          if(!str || !strncmp(str, "]", 1)) break;
          n = fscanf(fd, " ");
          (void)n; /* avoid compiler warnings if n unused. can not remove n since ignoring
                    * fscanf return value yields another warning */
        }
      }
      break;
     default:
      if( tag[0] == '{' ) ungetc(tag[0], fd);
      read_record(tag[0], fd, 0);
      break;
    }
    read_line(fd, 0); /* discard any remaining characters till (but not including) newline */

    if(xctx->schvhdlprop) {
      char *str = xctx->sch[xctx->currsch];
      get_tok_value(xctx->schvhdlprop, "type",0);
      ty = xctx->tok_size;
      if(!xctx->schsymbolprop && ty && !strcmp(str + strlen(str) - 4,".sym")) {
        str = xctx->schsymbolprop;
        xctx->schsymbolprop = xctx->schvhdlprop;
        xctx->schvhdlprop = str;
      }
    }
    if(!xctx->file_version[0]) {
      my_snprintf(xctx->file_version, S(xctx->file_version), "1.0");
      dbg(1, "read_xschem_file(): no file_version, assuming file_version=%s\n", xctx->file_version);
    }
  }
  int_hash_free(&xctx->floater_inst_table);
}

void load_ascii_string(char **ptr, FILE *fd)
{
 int c, escape=0;
 int i=0, begin=0;
 char *str=NULL;
 int strlength=0;

 for(;;)
 {
  if(i+5>strlength) my_realloc(_ALLOC_ID_, &str,(strlength+=CADCHUNKALLOC));
  c=fgetc(fd);
  if (c=='\r') continue;
  if(c==EOF) {
    fprintf(errfp, "EOF reached, malformed {...} string input, missing close brace\n");
    my_free(_ALLOC_ID_, ptr);
    my_free(_ALLOC_ID_, &str);
    return;
  }
  if(begin) {
    if(!escape) {
      if(c=='}') {
        str[i]='\0';
        break;
      }
      if(c=='\\') {
        escape=1;
        continue;
      }
    }
    str[i]=(char)c;
    escape = 0;
    ++i;
  } else if(c=='{') begin=1;
 }
 dbg(2, "load_ascii_string(): string read=%s\n",str? str:"<NULL>");
 my_strdup(_ALLOC_ID_, ptr, str);
 dbg(2, "load_ascii_string(): loaded %s\n",*ptr? *ptr:"<NULL>");
 my_free(_ALLOC_ID_, &str);
}

void make_symbol(void)
{
 char name[1024]; /* overflow safe 20161122 */

 if( strcmp(xctx->sch[xctx->currsch],"") )
 {
  my_snprintf(name, S(name), "make_symbol {%s}", xctx->sch[xctx->currsch] );
  dbg(1, "make_symbol(): making symbol: name=%s\n", name);
  tcleval(name);
  /* self-log at the shared core: covers `xschem make_symbol` (menu/toolbar/script)
   * and the keyboard 'a' inline handler, both of which call make_symbol() after a
   * save+confirm. One line, no double-log (neither caller logs separately). The sym
   * menu's "Make symbol from schematic" uses the make_symbol_dialog Tcl proc instead
   * (custom view / modify), a still-unlogged non-File-menu path -- deferred (0061). */
  log_action("xschem make_symbol");
 }

}

/* ISSUE 1974: one write that goes BESIDE the file and takes its place only when it is whole
 * (beside_open(), beside_close(), below save_failed_alert()). */
/* issue 2219: fd is a second descriptor on the file that was made, taken when it was made and
 * held until the last look at a name is done (part_id_done()); -1: none. A file's number is
 * free the moment its last name and its last descriptor are gone, and is given to the next
 * file made there: device and number tell "our file" only while this descriptor is open. */
typedef struct { int known; struct stat st; int fd; } Part_id; /* issue 1990: part_open_new() */
typedef struct {
  char target[PATH_MAX]; /* the file that is replaced: the name, or what a symbolic link leads to */
  char part[PATH_MAX];   /* the hidden file beside it that is written */
  struct stat old;       /* the file as it was, when there is one */
  int exists;            /* 1: there is a file under the name */
  int beside;            /* 1: written to `part`; 0: written in place */
  int keep;              /* 1: the file itself must stay (a second name, another user's file, a
                          * group the new file cannot take): written to `part` all the same, and
                          * the bytes of the whole part file then go in place */
  int refused;           /* after a NULL of beside_open(): 1 the file or its folder cannot be
                          * written (issue 1960); 2 no new file can be made beside it and that is
                          * not the folder's doing (a full disk): nothing was touched */
  int err;               /* the errno of that refusal, or of a putting in place that failed */
  int cut;               /* after a 0 of beside_close(): the write was in place, the file may be cut */
  Part_id id;            /* issue 1990: what the hidden file is, as it was made (part_is_ours()) */
  int look;              /* issue 2219: 1: the caller looks at the name once more after a 1 of
                          * beside_close() (save_schematic(): save_name_holds_it()) and gives
                          * id.fd back itself; 0: beside_close() gives it back on every road */
} Beside_write;
static FILE *beside_open(const char *name, Beside_write *w);
static void beside_last_bits(FILE *fd, Beside_write *w);
static int beside_close(const char *name, Beside_write *w, int ok);

/* ISSUE 1974: A NEW FILE THAT WAS WRITTEN IN PLACE AND CUT IS REMOVED: WHAT THE WRITE
 * MADE, NEVER THE NAME. For a plain name that is the name. For a name that is a symbolic link
 * to a file that was not there, the write went through the link and made the file it leads
 * to: that cut file goes, and the link stays as the user made it (removing the name would
 * take the link away and leave the cut file). The link is asked of Tcl again
 * (save_link_target, xschem.tcl), now that the file it leads to is there; a link that still
 * leads nowhere, or an asker that is not there, removes nothing. */
static void unlink_made(const char *name)
{
#ifdef __unix__
  const char *lt;
  tclsetvar("save_unwritable_file", name);
  tcleval("if {[info procs save_link_target] ne {}} {save_link_target $save_unwritable_file} "
          "else {set save_unwritable_kind -}");
  lt = tclresult();
  if(!strcmp(lt, "-")) return;
  if(lt[0]) {
    xunlink(lt);
    return;
  }
#endif
  xunlink(name);
}

/* ISSUE 1975: THE OTHER WRITES SAY WHAT WAS NOT WRITTEN, WHY, AND THE WAY OUT. Three writes that
 * are not a Save of the sheet answered a file that cannot be opened for writing with `file
 * opening for write failed!` alone: make_schematic() (the schematic made from a selection),
 * create_sch_from_sym() (Make schematic from symbol) and save_selection() (the selection and the
 * clipboard files). kind: schematic, selection or clipboard. The words are
 * other_write_failed_alert's (xschem.tcl); the old ones stand when that proc is not there. */
static void other_write_failed_alert(const char *kind, const char *name)
{
  tclsetvar("save_unwritable_file", name ? name : "");
  tclsetvar("save_unwritable_kind", kind);
  tcleval("if {[info procs other_write_failed_alert] ne {}} "
          "{other_write_failed_alert $save_unwritable_kind $save_unwritable_file} "
          "else {alert_ {file opening for write failed!} {}}");
}

/* issue 1975: 0 when the file could not be opened or written in full (said); 1 otherwise,
 * also when nothing is selected and nothing is written, as before. */
static int make_schematic(const char *schname)
{
  FILE *fd=NULL;
  int ok = 1;
  Beside_write bw;

  rebuild_selected_array();
  if(!xctx->lastsel)  return 1;
  /* issue 1975: the same road as the save (beside_open()): a schematic that is already there
   * under the name is as it was when this write fails */
  if (!(fd = beside_open(schname, &bw)))
  {
    fprintf(errfp, "make_schematic(): problems opening file %s \n", schname);
    other_write_failed_alert("schematic", schname); /* issue 1975 */
    return 0;
  }
  fprintf(fd, "v {xschem version=%s file_version=%s}\n", XSCHEM_VERSION, XSCHEM_FILE_VERSION);
  fprintf(fd, "G {}");
  fputc('\n', fd);
  fprintf(fd, "V {}");
  fputc('\n', fd);
  fprintf(fd, "E {}");
  fputc('\n', fd);
  fprintf(fd, "S {}");
  fputc('\n', fd);
  fprintf(fd, "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\n");
  fprintf(fd, "%s\n", "template=\"name=x1\"");
  fprintf(fd, "%s", "}\n");
  fputc('\n', fd);
  save_line(fd, 1);
  save_box(fd, 1);
  save_arc(fd, 1);
  save_polygon(fd, 1);
  save_text(fd, 1);
  save_wire(fd, 1);
  save_inst(fd, 1);
  if(ferror(fd)) ok = 0;
  if(fflush(fd)) ok = 0;
  beside_last_bits(fd, &bw); /* issue 1990 */
  if(fclose(fd)) ok = 0;
  if(!beside_close(schname, &bw, ok)) {
    fprintf(errfp, "make_schematic(): the write of %s failed\n", schname);
    /* written in place (a name that could not be replaced) and cut: a file that was there
     * before is said to be incomplete; a new one is not left under the name */
    if(bw.cut && !bw.exists) unlink_made(schname);
    other_write_failed_alert(bw.cut && bw.exists ? "schematic_cut" : "schematic", schname);
    return 0;
  }
  return 1;
}

static int order_changed;
static int pin_compare(const void *a, const void *b)
{
  int pinnumber_a, pinnumber_b;
  const char *tmp;
  int result;
  xRect *aa = (xRect *)a;
  xRect *bb = (xRect *)b;

  tmp = get_tok_value(aa->prop_ptr, "sim_pinnumber", 0);
  pinnumber_a = tmp[0] ?  atoi(tmp) : -1;
  tmp = get_tok_value(bb->prop_ptr, "sim_pinnumber", 0);
  pinnumber_b = tmp[0] ?atoi(tmp) : -1;
  result =  pinnumber_a < pinnumber_b ? -1 : pinnumber_a == pinnumber_b ? 0 : 1;
  if(result >= 0) order_changed = 1;
  return result;
}

static int schpin_compare(const void *a, const void *b)
{
  int pinnumber_a, pinnumber_b;
  int result;

  pinnumber_a = ((Sch_pin_record *) a)->pinnumber;
  pinnumber_b = ((Sch_pin_record *) b)->pinnumber;
  result =  pinnumber_a < pinnumber_b ? -1 : pinnumber_a == pinnumber_b ? 0 : 1;
  if(result >= 0) order_changed = 1;
  return result;
}


static void sort_symbol_pins(xRect *pin_array, int npins, const char *name)
{
  int j, do_sort = 0;
  const char *pinnumber;
  order_changed = 0;

  if(npins > 0) do_sort = 1; /* no pins, no sort... */
  /* do not sort if some pins don't have pinnumber attribute */
  for(j = 0; j < npins; ++j) {
    pinnumber = get_tok_value(pin_array[j].prop_ptr, "sim_pinnumber", 0);
    if(!pinnumber[0]) do_sort = 0;
  }
  if(do_sort) {
    qsort(pin_array, npins, sizeof(xRect), pin_compare);
    if(order_changed) {
      dbg(1, "Symbol %s has pinnumber attributes on pins. Pins will be sorted\n", name);
    }
  }
}

/* Caller must free returned pointer (if not NULL)
 * number of i/o ports found returned into npins */
Sch_pin_record *sort_schematic_pins(int *npins)
{
  int i, do_sort = -1;
  const char *pinnumber;
  Sch_pin_record *pinnumber_list = NULL;
  char *type;
  int lvs_ignore = tclgetboolvar("lvs_ignore");

  *npins = 0;
  order_changed = 0;
  for(i=0;i<xctx->instances; ++i) {
    if(skip_instance(i, 1, lvs_ignore)) continue;
    type = (xctx->inst[i].ptr + xctx->sym)->type;
    if( type && IS_PIN(type)) {
      (*npins)++;
    }
  }
  pinnumber_list = my_malloc(_ALLOC_ID_, sizeof(Sch_pin_record) * *npins);
  *npins = 0;
  for(i=0;i<xctx->instances; ++i) {
    if(skip_instance(i, 1, lvs_ignore)) continue;
    type = (xctx->inst[i].ptr + xctx->sym)->type;
    if( type && IS_PIN(type)) {
      int n;
      if(do_sort == -1) do_sort = 1;
      pinnumber = get_tok_value(xctx->inst[i].prop_ptr, "sim_pinnumber", 0);
      if(!pinnumber[0]) {
        do_sort = 0;
        n = 0;
      } else {
        n = atoi(pinnumber);
      }
      pinnumber_list[*npins].pinnumber = n;
      pinnumber_list[*npins].n = i;
      (*npins)++;
    }
  }
  if(do_sort) {
    qsort(pinnumber_list, *npins, sizeof(Sch_pin_record), schpin_compare);
  }
  return pinnumber_list;
}

/* ALWAYS call with absolute path in schname!!! */
/* return value:
 *   0 : did not save
 *   1 : schematic saved
 */
/* Build the backup ("~") filename for a cell path by inserting '~' before the
 * extension: /p/cell.sch -> /p/cell~.sch, /p/cell.sym -> /p/cell~.sym.
 * Returns 1 on success, 0 (and empties dest) if src has no .sch/.sym extension. */
int backup_file_name(char *dest, int destsize, const char *src)
{
  const char *dot;
  int stem;
  dest[0] = '\0';
  if(!src || !src[0]) return 0;
  dot = strrchr(src, '.');
  if(!dot || (strcmp(dot, ".sch") && strcmp(dot, ".sym"))) return 0;
  stem = (int)(dot - src);
  /* avoid my_snprintf %.*s: the fallback my_snprintf supports only minimal specifiers */
  if(stem + 1 + (int)strlen(dot) + 1 > destsize) return 0; /* +1 for '~', +1 for NUL */
  memcpy(dest, src, stem);
  dest[stem] = '~';
  strcpy(dest + stem + 1, dot); /* dot includes leading '.', e.g. -> "~.sch" */
  return 1;
}

static int backup_claimed_elsewhere(const char *bak);
static int backup_held_by_a_window(const char *bak); /* issue 2291: asked by backup_aside_due() too */
static int sheet_edits_held_elsewhere(const char *file); /* issues 2076, 2077: asked by carry_check() too */
static int backup_being_taken = 0; /* issue 2099: 1 while load_backup_as() takes a sheet from an autosave file */
static int backup_same_file(const char *a, const char *b); /* issue 2041; asked by backup_line_note() too */
static int level_unwritten_pending = 0; /* issue 2097: level_from_tab() to level_backup_note() */

/* ISSUE 2100: WHICH LINE OF EDITS THE SHEET IN THIS WINDOW IS OF. A window that took its sheet
 * from an autosave file another window or tab relies on (xctx->backup_shared after the take)
 * goes on from that tab's very sheet (issue 2040): the file's name is kept, through this
 * window's own edits too (xctx->backup_line_of). A window that read the cell from its own
 * file is of another line: what it writes into the autosave file is its own sheet.
 * backup_line_note(): after a take that worked (load_backup_as(), load_backup_mine()).
 * backup_line_read(): at every read (load_schematic()); the name goes when the file read is
 * that cell itself. A read of the autosave file, of another cell or of a level below leaves it. */
static void backup_line_note(const char *cellfile)
{
  Xschem_ctx **ctxs = get_save_xctx();
  Xschem_ctx *c;
  char bak[PATH_MAX], other[PATH_MAX];
  int w;
  if(!xctx->backup_shared || !backup_file_name(bak, S(bak), cellfile)) return;
  my_strncpy(xctx->backup_line_of, bak, S(xctx->backup_line_of));
  /* ...and the tab it was taken from, where that tab shows the sheet (a tab that is below it
   * notes itself at its way up): the two are one line from now on, whichever is cleared */
  for(w = 0; w < MAX_NEW_WINDOWS; ++w) {
    c = ctxs[w];
    if(!c || c == xctx || !c->backup_owned[0] || !c->sch[c->currsch] ||
       !backup_file_name(other, S(other), c->sch[c->currsch]) || !backup_same_file(other, bak) ||
       !backup_same_file(c->backup_owned, bak)) continue;
    my_strncpy(c->backup_line_of, c->backup_owned, S(c->backup_line_of)); /* in its own spelling (issue 2041) */
  }
}

static void backup_line_read(const char *file)
{
  char bak[PATH_MAX];
  if(xctx->backup_line_of[0] && backup_file_name(bak, S(bak), file) &&
     backup_same_file(bak, xctx->backup_line_of)) xctx->backup_line_of[0] = '\0';
}
static const char *load_content_from = NULL; /* issue 1999, see the read in load_schematic() */

/* ISSUE 1980 -- IS THE FILE STILL THE ONE THIS WINDOW WROTE. A window knew its autosave file by
 * its PATH alone (xctx->backup_owned). Another session that edits the same cell writes the same
 * path, and this window's discard (the `No` of a close, of a quit, of the way up, of File > Open;
 * a reload answered Yes) then removed that session's unsaved edits. What the file IS is noted
 * where this session writes it or takes it over (write_backup(), load_backup_as()): device, inode,
 * size and time. The removal that goes by ownership (remove_backup_file_if_owned()) leaves a file
 * that is no longer that, and gives up the claim.
 * Every window or tab of this session that names the same file gets the note: two tabs on one
 * cell write one file in turn, and the file is this session's whichever of them wrote it last. */
static long backup_stat_nsec(const struct stat *sb)
{
#if defined(__linux__) && defined(st_mtime)
  return (long)sb->st_mtim.tv_nsec;   /* st_mtime is a macro where the system has st_mtim */
#elif defined(__linux__) && defined(__GLIBC__)
  return (long)sb->st_mtimensec;      /* glibc under an older feature set */
#else
  (void)sb;
  return 0;
#endif
}

/* issue 2291: the nanoseconds of the file's CHANGE time, where the system gives them (as above) */
static long backup_stat_cnsec(const struct stat *sb)
{
#if defined(__linux__) && defined(st_mtime)
  return (long)sb->st_ctim.tv_nsec;
#elif defined(__linux__) && defined(__GLIBC__)
  return (long)sb->st_ctimensec;
#else
  (void)sb;
  return 0;
#endif
}

/* ISSUE 2041 -- ONE FILE UNDER TWO SPELLINGS OF ITS PATH IS ONE FILE. Where one window or tab
 * of this xschem asks about the autosave file of ANOTHER (backup_note_identity(),
 * level_backup_removed_here(), backup_claimed_elsewhere(), backup_held_by_a_window(),
 * backup_disown_unheld()) the two paths were compared as they are spelled. A bench opened in a
 * second tab through a linked folder is the same file under another spelling, and the tab that
 * had gone down from it was not told of what the second tab did to that file. Asked of the
 * file itself: the same spelling; or both are there and are one file (device and inode, links
 * followed); or neither is there (not written yet, or removed a moment ago) and they are the
 * same name in one folder. One there and one not: two files. Without __unix__ the spelling
 * alone, as before. Reads only. */
static int backup_same_file(const char *a, const char *b)
{
#ifdef __unix__
  struct stat sa, sb;
  char da[PATH_MAX], db[PATH_MAX];
  char *ta, *tb;
  int ea, eb;
#endif
  if(!a || !b || !a[0] || !b[0]) return 0;
  if(!strcmp(a, b)) return 1;
#ifdef __unix__
  ea = !stat(a, &sa);
  eb = !stat(b, &sb);
  if(ea || eb) return ea && eb && sa.st_dev == sb.st_dev && sa.st_ino == sb.st_ino;
  my_strncpy(da, a, S(da));
  my_strncpy(db, b, S(db));
  ta = strrchr(da, '/');
  tb = strrchr(db, '/');
  if(!ta || !tb || strcmp(ta, tb)) return 0;
  ta[ta == da ? 1 : 0] = '\0';
  tb[tb == db ? 1 : 0] = '\0';
  if(stat(da, &sa) || stat(db, &sb)) return 0;
  return sa.st_dev == sb.st_dev && sa.st_ino == sb.st_ino;
#else
  return 0;
#endif
}

/* issue 2040: 1 when the file `bak` (sb: its stat) holds, byte for byte, the sheet context c
 * kept of that level at its way down (level_backup_note()) */
static int level_backup_same_bytes(Xschem_ctx *c, int level, const char *bak, const struct stat *sb)
{
  FILE *fd;
  char *buf;
  size_t n = c->sch_backup_copy_len[level];
  int same;
  if(!c->sch_backup_copy[level] || !n || (size_t)sb->st_size != n || !(fd = fopen(bak, "rb"))) return 0;
  buf = my_malloc(_ALLOC_ID_, n);
  same = (fread(buf, 1, n, fd) == n && !memcmp(buf, c->sch_backup_copy[level], n));
  fclose(fd);
  my_free(_ALLOC_ID_, &buf);
  return same;
}

/* ISSUE 2300: A SUM OF A FILE'S BYTES, for "are these the bytes this session wrote". The whole
 * file `file` (sb: what it is) is read once; two sums of 32 bits over its words, each step a
 * one-to-one map of the sum so far, so two files that differ in one word never have the same
 * first sum. 1: sum[] is of exactly sb->st_size bytes. 0: the file could not be read whole, or
 * is not the size sb says (it changed meanwhile): no sum. Reads only. */
static int backup_file_sum(const char *file, const struct stat *sb, unsigned int sum[2])
{
  FILE *fd;
  unsigned char *buf;
  size_t n = (size_t)sb->st_size, i;
  unsigned int a = 2166136261u, b = 2654435769u, w;

  if(!S_ISREG(sb->st_mode) || !(fd = fopen(file, "rb"))) return 0;
  buf = my_malloc(_ALLOC_ID_, n + 1);
  if(fread(buf, 1, n, fd) != n || fgetc(fd) != EOF) {
    fclose(fd);
    my_free(_ALLOC_ID_, &buf);
    return 0;
  }
  fclose(fd);
  for(i = 0; i + 4 <= n; i += 4) {
    w = (unsigned int)buf[i] | ((unsigned int)buf[i + 1] << 8) |
        ((unsigned int)buf[i + 2] << 16) | ((unsigned int)buf[i + 3] << 24);
    a = (a ^ w) * 16777619u;
    b = (b + w) * 2246822519u;
    b ^= b >> 13;
  }
  for(; i < n; ++i) {
    a = (a ^ (unsigned int)buf[i]) * 16777619u;
    b = (b + (unsigned int)buf[i] + 1u) * 2246822519u;
    b ^= b >> 13;
  }
  my_free(_ALLOC_ID_, &buf);
  sum[0] = a & 0xffffffffu;
  sum[1] = b & 0xffffffffu;
  return 1;
}

static void backup_note_identity(const char *bak)
{
  Xschem_ctx **ctxs = get_save_xctx();
  Xschem_ctx *c;
  struct stat sb;
  int ok = !stat(bak, &sb), w;
  unsigned int sum[2];
  int summed = ok && backup_file_sum(bak, &sb, sum); /* issue 2300: and what its bytes are */

  if(!summed) { sum[0] = 0; sum[1] = 0; }
  xctx->backup_owned_known = ok;
  if(ok) { xctx->backup_owned_st = sb; xctx->backup_owned_nsec = backup_stat_nsec(&sb); }
  xctx->backup_owned_summed = summed;
  xctx->backup_owned_sum[0] = sum[0];
  xctx->backup_owned_sum[1] = sum[1];
  for(w = 0; w < MAX_NEW_WINDOWS; ++w) {
    c = ctxs[w];
    if(!c || c == xctx || !backup_same_file(bak, c->backup_owned)) continue;
    c->backup_owned_known = ok;
    if(ok) { c->backup_owned_st = sb; c->backup_owned_nsec = backup_stat_nsec(&sb); }
    c->backup_owned_summed = summed;
    c->backup_owned_sum[0] = sum[0];
    c->backup_owned_sum[1] = sum[1];
  }
  /* issue 1999: and the record of every level above that is carried in this file
   * (level_backup_note()): the note says what the file is now.
   * ISSUE 2040: ...AND WHOSE SHEET IS IN IT. A tab of this xschem that wrote the file of a
   * sheet ANOTHER tab went down from used to keep it that tab's own, so that tab's way back up
   * read the writer's sheet as its own and its own edit was gone, with nothing said. The
   * record now tells it (sch_backup_tab[]: 1): the file holds another tab's sheet, unless its
   * bytes are the very sheet that tab left. Such a file is not taken by that tab's way up
   * (level_backup_replaced()), which shows its own bench and says so. A level that shares
   * one line of edits with another tab (3: level_backup_taken(), level_backup_note()) is as
   * it was before that issue: the note is renewed and nothing else. */
  for(w = -1; w < MAX_NEW_WINDOWS; ++w) {
    char other[PATH_MAX];
    int i;
    c = (w < 0) ? xctx : ctxs[w];
    if(!c || (w >= 0 && c == xctx)) continue;
    for(i = 0; i < c->currsch && i < CADMAXHIER; ++i) {
      if(!c->sch_backup_mine[i] || !c->sch[i] ||
         !backup_file_name(other, S(other), c->sch[i]) || !backup_same_file(bak, other)) continue;
      c->sch_backup_known[i] = ok;
      if(ok) { c->sch_backup_st[i] = sb; c->sch_backup_nsec[i] = backup_stat_nsec(&sb); }
      if(c != xctx && c->sch_backup_tab[i] != 3) {
        c->sch_backup_tab[i] = (ok && level_backup_same_bytes(c, i, bak, &sb)) ? 0 : 1;
      }
      /* issue 2096: a level that shares this line of edits takes the file as it is now at its
       * way up: its sheet is then the one this window has just written or taken, and as old */
      else if(c != xctx && ok && xctx->currsch >= 0 && xctx->currsch < CADMAXHIER) {
        c->sch_saved_elsewhere[i] = xctx->sch_saved_elsewhere[xctx->currsch];
      }
    }
  }
}

/* 1 when `bak` is on the disk and is the file noted above: nothing has replaced it since */
static int backup_is_as_noted(const char *bak)
{
  struct stat sb;
  if(!xctx->backup_owned_known || stat(bak, &sb)) return 0;
  return sb.st_dev == xctx->backup_owned_st.st_dev && sb.st_ino == xctx->backup_owned_st.st_ino &&
         sb.st_size == xctx->backup_owned_st.st_size && sb.st_mtime == xctx->backup_owned_st.st_mtime &&
         backup_stat_nsec(&sb) == xctx->backup_owned_nsec;
}

/* ISSUE 2300: THE BYTES DECIDE. 1 when the file `bak` (sb: what it is now), which is no longer
 * the file noted (another time, another inode), holds the very bytes this session wrote last
 * under that name: something gave the file another time or put the same bytes there again (a
 * touch, a restore, a tool that copies a folder), and nobody else's work is in it. The note
 * is then renewed for this window and for every window of this session that holds the name,
 * so the next look is the cheap one. A file of another size, or one whose sum was never taken,
 * answers 0. The file is read only when the note differs. */
static int backup_holds_noted_bytes(const char *bak, const struct stat *sb)
{
  Xschem_ctx **ctxs = get_save_xctx();
  Xschem_ctx *c;
  unsigned int sum[2];
  int w;

  if(!xctx->backup_owned_known || !xctx->backup_owned_summed) return 0;
  if(sb->st_size != xctx->backup_owned_st.st_size) return 0;
  if(!backup_file_sum(bak, sb, sum)) return 0;
  if(sum[0] != xctx->backup_owned_sum[0] || sum[1] != xctx->backup_owned_sum[1]) return 0;
  for(w = -1; w < MAX_NEW_WINDOWS; ++w) {
    c = (w < 0) ? xctx : ctxs[w];
    if(!c || (w >= 0 && c == xctx) || !c->backup_owned_known) continue;
    if(c != xctx && !backup_same_file(bak, c->backup_owned)) continue;
    c->backup_owned_st = *sb;
    c->backup_owned_nsec = backup_stat_nsec(sb);
  }
  return 1;
}

/* ISSUE 1999 -- THE SAME QUESTION FOR A LEVEL ABOVE THE SHEET ON SCREEN. A window knew the
 * autosave file of a level it had gone down from by a mark alone (xctx->sch_backup_mine[]). With
 * another xschem on the same bench, which writes the same path, the way back up read that
 * session's sheet as this window's (a Yes then saved it into the cell, in place of this
 * window's own edit), and a close from inside the block removed that session's file. What the
 * file IS is now noted for each level where the way down sets the mark: what
 * backup_owned_st holds, the cell file's time as this window knew it, and the file's bytes,
 * which are the only copy of this window's sheet once another session has replaced the file.
 * A file that is no longer the one noted is neither taken (go_back(): level_backup_replaced(),
 * level_backup_return()) nor removed (ask_drop_unsaved(): level_backup_as_noted()).
 * One xschem alone is as before: a tab of the same session that writes the path renews the
 * record (backup_note_identity()), and a file that is gone is a file that is gone. */
void level_backup_forget(Xschem_ctx *c, int level)
{
  if(!c || level < 0 || level >= CADMAXHIER) return;
  c->sch_backup_known[level] = 0;
  c->sch_backup_tab[level] = 0; /* issue 2040 */
  c->sch_backup_unwritten[level] = 0; /* issue 2097 */
  c->sch_backup_copy_len[level] = 0;
  if(c->sch_backup_copy[level]) my_free(_ALLOC_ID_, &c->sch_backup_copy[level]);
  if(c->sch_backup_held_for[level]) my_free(_ALLOC_ID_, &c->sch_backup_held_for[level]);
}

/* 1 when `bak` is on the disk and is the file noted for that level of context c.
 * ISSUE 2300: THE BYTES DECIDE HERE AS FOR THE SHEET ON SCREEN (backup_holds_noted_bytes()). A
 * file that is no longer the one noted (another time, another inode) and holds, byte for byte,
 * the sheet this window kept of that level at its way down (level_backup_note()) is that
 * level's own file: something gave it another time or put the same bytes there again (a
 * touch, a restore, a tool that copies a folder), and nobody else's work is in it. The way up
 * said that the file was not this window's, and the next edit kept a copy of the window's
 * own sheet aside as another session's work. The level's note is renewed instead, so the way
 * up takes the file as its own (level_backup_replaced()), a discard from inside the block
 * removes it (ask_drop_unsaved()), and the next edit keeps nothing aside. A file with other
 * bytes, and a level whose bytes were not kept, answer 0 as before. The file is read only
 * when the note differs. */
static int level_backup_as_noted(Xschem_ctx *c, int level, const char *bak)
{
  struct stat sb;
  if(level < 0 || level >= CADMAXHIER || !c->sch_backup_known[level] || stat(bak, &sb)) return 0;
  if(sb.st_dev == c->sch_backup_st[level].st_dev && sb.st_ino == c->sch_backup_st[level].st_ino &&
     sb.st_size == c->sch_backup_st[level].st_size && sb.st_mtime == c->sch_backup_st[level].st_mtime &&
     backup_stat_nsec(&sb) == c->sch_backup_nsec[level]) return 1;
  if(!level_backup_same_bytes(c, level, bak, &sb)) return 0;
  c->sch_backup_st[level] = sb;
  c->sch_backup_nsec[level] = backup_stat_nsec(&sb);
  return 1;
}

/* The record of the level being left, right after its mark was set (descend_schematic(),
 * descend_symbol()). The user's own way down has just written the file afresh
 * (descend_carry_check()), so the note of the sheet on screen is the note of this file. The
 * bytes are kept only of a file that is that note before and after the read. */
void level_backup_note(int level)
{
  char bak[PATH_MAX];
  FILE *fd;
  size_t n, got;
  int bad;

  if(level < 0 || level >= CADMAXHIER) return;
  level_backup_forget(xctx, level);
  /* issue 2097: what level_from_tab() found a moment ago for the level being left */
  xctx->sch_backup_unwritten[level] = level_unwritten_pending;
  level_unwritten_pending = 0;
  if(!xctx->sch_backup_mine[level] || !xctx->sch[level] ||
     !backup_file_name(bak, S(bak), xctx->sch[level]) || strcmp(bak, xctx->backup_owned)) return;
  xctx->sch_backup_known[level] = xctx->backup_owned_known;
  xctx->sch_backup_st[level] = xctx->backup_owned_st;
  xctx->sch_backup_nsec[level] = xctx->backup_owned_nsec;
  xctx->sch_backup_cell_time[level] = xctx->time_last_modify;
  /* issue 2040: a sheet taken from another tab's file, with no edit of its own since, is that
   * tab's line of edits (level_backup_taken()) */
  if(xctx->backup_shared) xctx->sch_backup_tab[level] = 3;
  if(!backup_is_as_noted(bak)) return;
  n = (size_t)xctx->backup_owned_st.st_size;
  if(!n || !(fd = fopen(bak, "rb"))) return;
  xctx->sch_backup_copy[level] = my_malloc(_ALLOC_ID_, n);
  got = fread(xctx->sch_backup_copy[level], 1, n, fd);
  bad = (got != n || ferror(fd));
  if(fclose(fd)) bad = 1;
  if(bad || !backup_is_as_noted(bak)) {
    my_free(_ALLOC_ID_, &xctx->sch_backup_copy[level]);
    return;
  }
  xctx->sch_backup_copy_len[level] = n;
}

/* the record travels with the hierarchy into a new tab or window (copy_hierarchy_data()) */
void level_backup_copy_to(Xschem_ctx *to, Xschem_ctx *from, int level)
{
  if(!to || !from || to == from || level < 0 || level >= CADMAXHIER) return;
  level_backup_forget(to, level);
  to->sch_backup_known[level] = from->sch_backup_known[level];
  to->sch_backup_st[level] = from->sch_backup_st[level];
  to->sch_backup_nsec[level] = from->sch_backup_nsec[level];
  to->sch_backup_cell_time[level] = from->sch_backup_cell_time[level];
  /* issue 2040: a copy is the other tab's line of edits, not an edit of its own (3); of a level
   * whose file another tab wrote or removed (1, 2) the copy says the same as the original */
  to->sch_backup_tab[level] = (from->sch_backup_tab[level] == 1 || from->sch_backup_tab[level] == 2) ?
                              from->sch_backup_tab[level] : 3;
  if(from->sch_backup_copy[level] && from->sch_backup_copy_len[level]) {
    to->sch_backup_copy[level] = my_malloc(_ALLOC_ID_, from->sch_backup_copy_len[level]);
    memcpy(to->sch_backup_copy[level], from->sch_backup_copy[level], from->sch_backup_copy_len[level]);
    to->sch_backup_copy_len[level] = from->sch_backup_copy_len[level];
  }
}

/* For go_back(), asked for the level it returns to before it reads anything. 0: the file is
 * taken as it always was (a level with no note, or with no bytes kept where bytes are needed).
 * Otherwise why this window's own bytes are shown in its place (level_backup_return()):
 *   1  the autosave file is on the disk and is NOT the file this window left there (another
 *      xschem on the same cell has written it);
 *   2  it is GONE and this process did not remove it (another xschem saved the cell or closed
 *      it: its save removes the file by its path), and the bytes are kept. A removal this
 *      process makes voids the note (level_backup_removed_here()), so one xschem with two tabs
 *      reads the saved cell there, as it always did;
 *   3  it is the file noted and cannot be opened for reading, and the bytes are kept (it used
 *      to come back as an empty sheet with its mark).
 * Issue 2040: the same for a file that another TAB OR WINDOW OF THIS XSCHEM has written with
 * a sheet of its own (1: sch_backup_tab[] is 1, backup_note_identity()) or has removed (2:
 * level_backup_removed_here() keeps that tab's bytes); level_backup_return() has the words. */
int level_backup_replaced(int level, const char *cellfile)
{
  char bak[PATH_MAX];
  struct stat sb;
  FILE *fd;
  int kept;
  if(level < 0 || level >= CADMAXHIER || !xctx->sch_backup_known[level]) return 0;
  if(!cellfile || !backup_file_name(bak, S(bak), cellfile)) return 0;
  kept = (xctx->sch_backup_copy[level] != NULL);
  if(stat(bak, &sb)) return kept ? 2 : 0;
  if(!level_backup_as_noted(xctx, level, bak)) return 1;
  if(xctx->sch_backup_tab[level] == 1) return 1; /* issue 2040: another tab's sheet is in it */
  if((fd = fopen(bak, "r"))) { fclose(fd); return 0; }
  return kept ? 3 : 0;
}

/* ISSUE 1999: DOES A LEVEL ABOVE THE SHEET ON SCREEN HOLD UNSAVED EDITS? One answer for every
 * place that counts such a level: hierarchy_modified() and ask_drop_unsaved() below, `xschem get
 * unsaved_levels` and `xschem get unsaved_elsewhere` (scheduler.c), and through them File > Quit
 * Xschem, Ctrl-w, the window's close button and a tab's own close. The level was left with its
 * edits in an autosave file this window wrote (sch_backup_mine[]), and either that file is still
 * beside the cell, as it always counted, or it is gone WITHOUT THIS PROCESS' DOING and the
 * window still holds its bytes: the way back up then shows them (level_backup_replaced(),
 * reason 2), so there is an edit to lose. Counted by the file alone, a Quit or a close pressed
 * from inside the block asked nothing about such a bench once another xschem had saved or
 * closed the cell, and the bench's edit went with the window.
 * A file this process removed itself (a save in a tab, a discard) does not count: its removal
 * voids the bytes (level_backup_removed_here()), and that edit is saved or thrown away
 * already. Reads only. */
int level_holds_edits(Xschem_ctx *c, int level)
{
  char bak[PATH_MAX];
  struct stat sb;
  if(!c || level < 0 || level >= c->currsch || level >= CADMAXHIER) return 0;
  if(!c->sch_backup_mine[level] || !c->sch[level] ||
     !backup_file_name(bak, S(bak), c->sch[level])) return 0;
  if(!stat(bak, &sb)) return 1;
  return c->sch_backup_known[level] && c->sch_backup_copy[level] != NULL;
}

/* THIS PROCESS HAS REMOVED THE AUTOSAVE FILE `bak` (a save in a tab, a discard, a clear): the
 * note every tab or window keeps of it for a level above is void, and so are the bytes. That
 * tab's way up then finds no file and reads the saved cell, as it always did inside one
 * xschem; only a file that went without this process' doing brings the kept bytes back
 * (level_backup_replaced(), reason 2).
 * ISSUE 2040: THAT HOLDS FOR THE WINDOW OR TAB THAT REMOVED IT. Another tab that went down from
 * the same sheet did not save or throw away ITS edits: its note stays, with its bytes, and
 * says who removed the file (sch_backup_tab[]: 2). Its way up shows its own bench and says so,
 * and a close from inside its block asks about that bench (level_holds_edits()), as with
 * another xschem session on the bench. Not so a level that shares one line of edits with
 * another tab (3): what that tab saved or threw away was this sheet too, as before. */
static void level_backup_removed_here(const char *bak)
{
  Xschem_ctx **ctxs = get_save_xctx();
  Xschem_ctx *c;
  char other[PATH_MAX];
  int w, i;
  for(w = -1; w < MAX_NEW_WINDOWS; ++w) {
    c = (w < 0) ? xctx : ctxs[w];
    if(!c || (w >= 0 && c == xctx)) continue;
    for(i = 0; i < c->currsch && i < CADMAXHIER; ++i) {
      if(!c->sch_backup_mine[i] || !c->sch[i] ||
         !backup_file_name(other, S(other), c->sch[i]) || !backup_same_file(bak, other)) continue;
      if(c == xctx) level_backup_forget(c, i);
      /* one line of edits stays one: only the note is void (nothing is counted, and the way up
       * reads the saved cell, as before). The mark and the bytes stay, so that a file the
       * saving tab writes after its save is still this line's (it was read as another tab's
       * sheet, with no bytes to show: "the edits are gone", of a tab that never had any) */
      else if(c->sch_backup_tab[i] == 3) c->sch_backup_known[i] = 0;
      else c->sch_backup_tab[i] = 2; /* issue 2040 */
    }
  }
}

/* `xschem backup removed <file>`: the same for a removal this xschem makes in Tcl (the No of
 * the offer of an earlier session's file, the removal a close makes after its saves) */
void level_backup_removed_in_tcl(const char *bak)
{
  if(bak && bak[0]) level_backup_removed_here(bak);
}

/* ISSUE 2040: ONE LINE OF EDITS IN TWO TABS IS AS IT WAS. A tab that a door opens beside a sheet
 * (File > Open selected schematic in new window, the Descend form's New tab) takes the sheet's
 * unsaved edits from the autosave file, and so does the way up of a tab that was given the
 * levels above by such a door: that tab starts from the other tab's very sheet, and what it
 * edits, saves or throws away from there is the same line of edits. For such a pair the
 * record stays what it was before that issue (sch_backup_tab[]: 3): a write renews the note
 * and the way up reads the file, a removal voids the note, nothing is counted and nothing is
 * said. Only a sheet that does NOT come from this file (the cell opened in another tab and
 * edited there) is another tab's sheet (1, 2).
 * Called where a window has just read `bak` as its sheet (load_backup_as_1()): every OTHER tab
 * that went down from that sheet and whose kept bytes are the file's, byte for byte, shares
 * its line with this one from now on. */
static void level_backup_taken(const char *bak)
{
  Xschem_ctx **ctxs = get_save_xctx();
  Xschem_ctx *c;
  char other[PATH_MAX];
  struct stat sb;
  int w, i;
  if(stat(bak, &sb)) return;
  for(w = 0; w < MAX_NEW_WINDOWS; ++w) {
    c = ctxs[w];
    if(!c || c == xctx) continue;
    for(i = 0; i < c->currsch && i < CADMAXHIER; ++i) {
      if(c->sch_backup_mine[i] && c->sch_backup_tab[i] == 0 && c->sch[i] &&
         backup_file_name(other, S(other), c->sch[i]) && backup_same_file(bak, other) &&
         level_backup_same_bytes(c, i, bak, &sb)) c->sch_backup_tab[i] = 3;
    }
  }
}

/* `xschem backup held <file>`: the bytes this window still holds of the sheet on screen, kept
 * at the way down and not shown at the way up (level_backup_return() could not read them
 * back), written into a NEW file the user names: a name that is there already is not written
 * (the cell's own name would replace the cell) and no link is followed. Only the bytes of the
 * sheet on screen: after another cell was opened in the window the bytes are still that
 * earlier sheet's, and nothing is written. They stay held until the next way down from this
 * sheet or the tab's close. 1 written; 0 the write failed; -1 nothing is held here; -2 the
 * bytes held are another sheet's; -3 the name is there already. */
int level_backup_held_write(const char *file)
{
  FILE *fd;
  int level = xctx->currsch;
  int ok;
  size_t n;
#ifdef __unix__
  int d;
#else
  struct stat sb;
#endif
  if(!file || !file[0] || level < 0 || level >= CADMAXHIER || !xctx->sch_backup_copy[level] ||
     !xctx->sch_backup_held_for[level]) return -1;
  if(!xctx->sch[level] || strcmp(xctx->sch_backup_held_for[level], xctx->sch[level])) return -2;
#ifdef __unix__
  d = open(file, O_WRONLY | O_CREAT | O_EXCL, 0666);
  if(d < 0) return errno == EEXIST ? -3 : 0;
  if(!(fd = fdopen(d, "wb"))) { close(d); return 0; }
#else
  if(!stat(file, &sb)) return -3;
  if(!(fd = fopen(file, "wb"))) return 0;
#endif
  n = xctx->sch_backup_copy_len[level];
  ok = (fwrite(xctx->sch_backup_copy[level], 1, n, fd) == n);
  if(ferror(fd)) ok = 0;
  if(fclose(fd)) ok = 0;
  return ok;
}

/* Autosave: write the current schematic content to its "~" backup file WITHOUT
 * touching the live buffer's identity, selection, timestamp or title (unlike
 * save_schematic). Used as the on-disk persistence of unsaved edits, so a descend
 * never has to save and edits survive a crash (doc/claude/specs/descend_hierarchy_in_memory.md).
 * NOT skipped for an untitled buffer -- it is a PRODUCER of <dir>/untitled~.sch (issue 0060,
 * gate note below). Skipped only when autosave_backup is off, during load, or on an empty name.
 *
 * ISSUE 1938 (second pass): IT ANSWERS WHETHER THE FILE NOW HOLDS THE BUFFER. 1 when the file was
 * opened, every byte was taken, and the flush and the close succeeded; 0 for everything else
 * (skipped, a file that cannot be opened, a write, flush or close that failed: a read-only file,
 * a full disk, a quota). It used to answer nothing and check nothing, so a caller that brings
 * the file up to date before it leaves the sheet (`xschem backup write`: quiet_walk_refusal in
 * src/xschem.tcl, ase::with_design_current in src/ase.tcl) could not tell a write from no write:
 * with the file left over from an EARLIER edit the level still counted as held, and the way back
 * read the older sheet into the window. Nothing else changes: what is written, when, and which
 * path is remembered as this session's are as before, and set_modify() does not read the answer
 * (the user's own way down and up is not touched; a write that fails there still says nothing,
 * doc/claude/issues/1938-*.md, Open).
 * What 1 cannot promise: a file system that accepts the bytes and loses them later. */
/* ISSUE 1958: the name the autosave file is written under before it takes the autosave file's
 * name: beside it (a rename never crosses a file system), hidden, with this process' number, and
 * ending in neither .sch nor .sym, so backup_file_name() builds nothing from it and nothing that
 * looks for a cell or for an autosave file (the cleanups at a save and at a discard, crash recovery,
 * the question about another session's file, which all go through backup_file_name()) can take it
 * for one: /p/cell~.sch -> /p/.cell~.sch.<pid>.part. 0 = the name does not fit. */
static int backup_part_name(char *dest, int destsize, const char *bak)
{
  const char *slash = strrchr(bak, '/');
  size_t dirlen = slash ? (size_t)(slash - bak) + 1 : 0;
  char tail[40];

  dest[0] = '\0';
  my_snprintf(tail, S(tail), ".%d.part", (int)getpid());
  if(strlen(bak) + 1 + strlen(tail) + 1 > (size_t)destsize) return 0;
  memcpy(dest, bak, dirlen);
  dest[dirlen] = '.';
  strcpy(dest + dirlen + 1, bak + dirlen);
  strcat(dest, tail);
  return 1;
}

/* ISSUE 1958, SECOND PASS: A PART FILE WHOSE PROCESS IS GONE IS REMOVED. A process killed between
 * the write and the rename leaves `.cell~.sch.<pid>.part` beside the cell. Nothing reads it (never:
 * it may be whole or cut, and it is not this session's), but it stood there for good, showed in
 * a file chooser with the filter `*` and in `git status`. It is removed here, for the cell whose
 * autosave file is `bak`: a name of exactly that form whose process number is not this process'
 * and names no process that lives (kill(pid, 0) answers ESRCH). Called after a good write that
 * makes the autosave file this window's (the first of a session for that cell; not at every
 * edit, so the cost of an edit is as it was) and wherever the cell's autosave file is removed
 * (a save, a discard). A part file of a live process, or of this one, is left alone. */
static void backup_part_sweep(const char *bak)
{
#ifdef __unix__
  char dir[PATH_MAX], pre[PATH_MAX], victim[PATH_MAX];
  const char *slash, *base, *q, *n;
  size_t prelen, len, dlen;
  long pid;
  DIR *d;
  struct dirent *e;

  if(!bak || !bak[0]) return;
  slash = strrchr(bak, '/');
  base = slash ? slash + 1 : bak;
  if(slash) {
    dlen = (size_t)(slash - bak);
    if(dlen == 0) dlen = 1; /* a cell in the root folder */
    if(dlen >= S(dir)) return;
    memcpy(dir, bak, dlen);
    dir[dlen] = '\0';
  } else {
    strcpy(dir, ".");
  }
  if(strlen(base) + 3 > S(pre)) return;
  my_snprintf(pre, S(pre), ".%s.", base);
  prelen = strlen(pre);
  if(!(d = opendir(dir))) return;
  while((e = readdir(d))) {
    n = e->d_name;
    len = strlen(n);
    if(len < prelen + 6 || strncmp(n, pre, prelen) || strcmp(n + len - 5, ".part")) continue;
    pid = 0;
    for(q = n + prelen; q < n + len - 5; q++) {
      if(*q < '0' || *q > '9' || pid > 99999999L) { pid = -1; break; }
      pid = pid * 10 + (*q - '0');
    }
    if(pid <= 0 || (pid_t)pid == getpid()) continue;
    if(!kill((pid_t)pid, 0) || errno != ESRCH) continue; /* it lives, or cannot be asked */
    if(strlen(dir) + 1 + len + 1 > S(victim)) continue;
    my_snprintf(victim, S(victim), "%s/%s", dir, n);
    xunlink(victim);
  }
  closedir(d);
#else
  (void)bak;
#endif
}

/* ISSUE 1990: THE HIDDEN FILE IS MADE NEW, FOR THIS WRITE ALONE, AND NO LINK IS FOLLOWED. The
 * hidden name (backup_part_name()) was opened as any file is: a name that was already there was
 * written into, and a symbolic link under it was followed, so the write emptied the file the
 * link led to and the link was then put in the cell's place. Nothing in the editor makes such a
 * link; in a folder that others can write, another person can. Now: what stands under the name
 * is removed first (the name carries this process' number, so it is no live other process'
 * file: issue 1958's rule stands), and the file is made with O_CREAT and O_EXCL, which never
 * follows a link and never opens a file that is there. A name that cannot be cleared (a folder)
 * answers NULL with EEXIST: the caller's road for a file that cannot be made.
 * like: the file whose group and permission bits the new file is to have (the cell for an
 * autosave file, the saved file for a save), with `bits` the bits wanted; NULL: the bits any
 * new file gets. With `like` the file is made readable and writable by its owner alone, is
 * given the group of `like` and then `bits`. Where the group cannot be given (the user is not
 * in it) the group's and the others' bits are left off and *nogroup is 1: the file is never
 * readable by more people than `like` is. id: what the file IS (device, inode), for
 * part_is_ours() before it takes a place.
 *
 * THROUGH THE DESCRIPTOR, NEVER BY THE NAME. The group and the bits are given to the open
 * file (fchown(), fchmod()), so that a link put under the name after the file was made gets
 * nothing: a name can be swapped between a look and a call, a descriptor cannot. What stands
 * under a name without following a link is asked of Tcl (name_lstat()) only where a look alone
 * is wanted (part_is_ours(), name_is_link()); nothing is given or written by a name after one.
 *
 * THE STAND-IN OF THE SUITES FOR A DISK THAT FILLS DURING THE WRITE. They used to plant a link
 * to /dev/full under the hidden name; no link is followed any more. In its place: the Tcl
 * variable ::part_file_full_for_test names ONE hidden file; when exactly that file is made
 * here, the variable is unset (once only, as the link was gone after one write) and the
 * stream's descriptor is turned to /dev/full, so the flush fails as on a full disk (ENOSPC) at
 * the same call as before. It leads nowhere else; nothing in the product sets the variable.
 * It is asked last, when the file is as the writer gets it. */
#ifdef __unix__
/* issue 2036: THE BUILD STOPS WHERE THE FLAG IS MISSING. A fallback stood here that gave the
 * flag the value 0 on a unix whose headers do not declare it at the level asked for at the
 * head of this file: the build went on, and an autosave file written in place was then opened
 * through a link with nothing said. A build that cannot refuse a link says so when it is
 * made. (The other platform's branch does not use the flag.) */
#ifndef O_NOFOLLOW
#error "save.c: no O_NOFOLLOW at _POSIX_C_SOURCE 200809L on this system: a write could follow a symbolic link (issue 2036). Name the feature level that declares the flag at the head of this file; do not define the flag as 0."
#endif
/* what stands under a name, a link not followed (0: something is there), and what the name
 * leads to; both asked of Tcl */
static int name_lstat(const char *name, Tcl_StatBuf *sb)
{
  Tcl_Obj *o = Tcl_NewStringObj(name, -1);
  int r;
  Tcl_IncrRefCount(o);
  r = Tcl_FSLstat(o, sb);
  Tcl_DecrRefCount(o);
  return r;
}

static int name_stat(const char *name, Tcl_StatBuf *sb)
{
  Tcl_Obj *o = Tcl_NewStringObj(name, -1);
  int r;
  Tcl_IncrRefCount(o);
  r = Tcl_FSStat(o, sb);
  Tcl_DecrRefCount(o);
  return r;
}

/* 1: a symbolic link stands under the name: something is there that leads nowhere, or what
 * the name itself is, is not what it leads to */
static int name_is_link(const char *name)
{
  Tcl_StatBuf lb, sb;
  if(name_lstat(name, &lb)) return 0;
  if(name_stat(name, &sb)) return 1;
  return lb.st_dev != sb.st_dev || lb.st_ino != sb.st_ino;
}
#endif

/* issue 2219: the descriptor that holds the made file's number is given back. Called on every
 * road once the last look that needs it is done (beside_close(), save_schematic(),
 * write_backup()), and before bytes are put in place: a removed part file gives its room back
 * only when nothing holds it open (part_bytes_in_place()). */
static void part_id_done(Part_id *id)
{
#ifdef __unix__
  if(id && id->fd >= 0) close(id->fd);
#endif
  if(id) id->fd = -1;
}

/* issue 1990: is the hidden name still the file part_open_new() made? Asked before the name
 * is given a group or bits, read back or renamed: each of those goes by the name, and a link
 * put under it meanwhile would be followed or put in the file's place. 1 also where the
 * file's identity was not taken (no such thing on this system).
 * issue 2219: BY DEVICE AND NUMBER, WHICH HOLD ONLY WHILE THE FILE IS HELD OPEN. The writers
 * close their stream before they ask; a hidden file deleted and made again by another program
 * in that instant was given the freed number, and that file was renamed into the cell's place
 * as "ours". id->fd (part_open_new()) is open during this look, so no other file can have the
 * number. THE CHECKS' DOOR: the Tcl variable ::part_last_look_for_test is read here and nothing
 * is done with it (a suite's read trace swaps the hidden name at this very call, as
 * ::save_last_look_for_test does for the look after the rename). Nothing in the product sets it. */
static int part_is_ours(const char *part, const Part_id *id)
{
#ifdef __unix__
  Tcl_StatBuf sb;
  if(!id || !id->known) return 1;
  (void)Tcl_GetVar(interp, "part_last_look_for_test", TCL_GLOBAL_ONLY);
  if(name_lstat(part, &sb)) return 0;
  return S_ISREG(sb.st_mode) && sb.st_dev == id->st.st_dev && sb.st_ino == id->st.st_ino;
#else
  (void)part; (void)id;
  return 1;
#endif
}

static FILE *part_open_new(const char *part, const struct stat *like, int bits, Part_id *id, int *nogroup)
{
#ifdef __unix__
  FILE *fd;
  struct stat sb;
  const char *full;
  int d = -1, tries, e, have;

  if(id) { id->known = 0; id->fd = -1; }
  if(nogroup) *nogroup = 0;
  for(tries = 0; tries < 2 && d < 0; tries++) {
    unlink(part);
    d = open(part, O_WRONLY | O_CREAT | O_EXCL | O_NOFOLLOW, like ? (S_IRUSR | S_IWUSR) : 0666);
    if(d < 0 && errno != EEXIST) break;
  }
  if(d < 0) return NULL;
  have = !fstat(d, &sb);
  if(id && have) {
    id->known = 1; id->st = sb;
    /* issue 2219: a second descriptor on this very file, before the stand-in below can turn
     * the first elsewhere; not handed to a program this one starts. Where none can be had the
     * looks go by device and number alone, as they did */
    id->fd = dup(d);
    if(id->fd >= 0) fcntl(id->fd, F_SETFD, FD_CLOEXEC);
  }
  if(like) {
    if((!have || sb.st_gid != like->st_gid) && fchown(d, (uid_t)-1, like->st_gid)) {
      if(nogroup) *nogroup = 1;
      bits = (bits & ~(S_IRWXG | S_IRWXO)) | S_IRUSR | S_IWUSR;
    }
    if(fchmod(d, (mode_t)bits)) { /* it stays its owner's alone */ }
  }
  full = Tcl_GetVar(interp, "part_file_full_for_test", TCL_GLOBAL_ONLY);
  if(full && full[0] && !strcmp(full, part)) {
    int f = open("/dev/full", O_WRONLY);
    Tcl_UnsetVar(interp, "part_file_full_for_test", TCL_GLOBAL_ONLY);
    if(f >= 0) { dup2(f, d); close(f); }
  }
  if(!(fd = fdopen(d, "w"))) {
    e = errno;
    close(d);
    part_id_done(id); /* issue 2219 */
    unlink(part);
    errno = e;
    return NULL;
  }
  return fd;
#else
  (void)like; (void)bits;
  if(id) { id->known = 0; id->fd = -1; }
  if(nogroup) *nogroup = 0;
  return fopen(part, "w");
#endif
}


/* ISSUE 1958: THE FILE IS WRITTEN BESIDE THE OLD ONE AND RENAMED, SO A WRITE THAT FAILS LEAVES THE
 * FILE OF THE LAST GOOD WRITE. It used to open the autosave file itself for writing, which emptied
 * it first: a write that then failed (a disk that fills, a quota) left a cut file where the last
 * good copy stood, and that cut file is what a crash recovery or the way back up would read.
 * Now, for a file this window wrote before (xctx->backup_owned) or when there is none: the sheet
 * goes to backup_part_name(), is flushed and closed, and only a whole file is renamed over the
 * autosave file. Anything that fails removes the part file and answers 0; the old file is as it was.
 *   - an old file that cannot be written (read-only) answers 0 before anything is written, as the
 *     open for writing did: a rename needs only the folder and would have replaced it silently, and
 *     the way down's refusal for it (autosave-write-failed, issue 1952) keeps its meaning;
 *   - a file that is NOT this window's (another session's, a leftover the user did not take) is
 *     never renamed over. Since issue 1974 it is not emptied first either: the
 *     sheet goes to the part file, and the bytes of the whole part file are put into it
 *     (part_bytes_in_place()); it is this window's from then on;
 *   - a folder that takes no new file (the system says so: EACCES, EPERM, EROFS, or a name too
 *     long): written in place, as before (see the body). A disk with no room for the part
 *     file's name is not such a folder: the autosave file is left as it is (issue 1974);
 *   - a part file left by a process that was killed during a write is never read by anything; it
 *     is removed once that process is gone (backup_part_sweep()). */
/* ISSUE 1974: THE BYTES OF A WHOLE PART FILE GO INTO THE FILE ITSELF, for a file that must stay
 * the file it is (a second name, another user's file, an autosave file that is not this
 * window's) or that cannot be replaced (beside_close()). The part file is read back and removed
 * first, so the room it took is there for the write. 1: the file holds them. 0: the part file
 * could not be read back, or the file could not be opened: it is as it was. -1: the write in
 * place failed and the file may be cut. The part file is gone in every case but one: a folder
 * that refuses the removal (it refused the rename too) keeps it until backup_part_sweep(). */
/* issue 1990: nofollow 1 (the autosave file's own name): the file is opened ONCE, with a link
 * not followed and nothing made, looked at through its descriptor (a plain file), cut and
 * written through it, and given the group and the bits of `like` through it where it is this
 * user's file. Nothing is done by the name after the open. nofollow 0 (a save in place): by
 * the name, as before; a cell that is a symbolic link is the user's own arrangement. */
static int part_bytes_in_place(const char *part, const char *name, int nofollow,
                               const struct stat *like, int bits)
{
  FILE *fd;
  char *bytes = NULL;
  size_t n = 0, got = 0;
  struct stat pb;
  int rd = 0, ok = 1;

  if(!stat(part, &pb) && (fd = fopen(part, "rb"))) {
    n = (size_t)pb.st_size;
    bytes = my_malloc(_ALLOC_ID_, n + 1);
    got = fread(bytes, 1, n, fd);
    rd = (got == n && !ferror(fd));
    fclose(fd);
  }
  xunlink(part);
  if(!rd) {
    if(bytes) my_free(_ALLOC_ID_, &bytes);
    return 0;
  }
  fd = NULL;
#ifdef __unix__
  if(nofollow) {
    struct stat ib;
    int d = open(name, O_WRONLY | O_NOFOLLOW);
    if(d >= 0 && (fstat(d, &ib) || !S_ISREG(ib.st_mode))) { close(d); d = -1; }
    if(d >= 0 && ftruncate(d, 0)) { close(d); d = -1; }
    if(d >= 0 && like && ib.st_uid == geteuid()) {
      if(ib.st_gid != like->st_gid && fchown(d, (uid_t)-1, like->st_gid))
        bits = (bits & ~(S_IRWXG | S_IRWXO)) | S_IRUSR | S_IWUSR;
      if(fchmod(d, (mode_t)bits)) { /* it keeps its bits */ }
    }
    if(d >= 0 && !(fd = fdopen(d, "wb"))) close(d);
  } else
#else
  (void)nofollow; (void)like; (void)bits;
#endif
  fd = fopen(name, "wb");
  if(!fd) { /* not opened: not emptied either */
    my_free(_ALLOC_ID_, &bytes);
    return 0;
  }
  if(n && fwrite(bytes, 1, n, fd) != n) ok = 0;
  if(ferror(fd)) ok = 0;
  if(fflush(fd)) ok = 0;
  if(fclose(fd)) ok = 0;
  my_free(_ALLOC_ID_, &bytes);
  return ok ? 1 : -1;
}

/* ISSUE 2291: AN EARLIER SESSION'S AUTOSAVE FILE THAT WAS NEVER ASKED ABOUT IS KEPT ASIDE BEFORE
 * THE FIRST EDIT WRITES OVER IT. The first edit of a sheet writes this session's sheet into the
 * autosave file beside the cell (write_backup()). When that file was left by an earlier session
 * and the question `Recover unsaved changes?` was never asked about it (a start that could not
 * ask before the edit came, a script's open, a block reached by the way down), the edit wrote
 * over the only copy of that session's unsaved work, with nothing said. Now such a file is
 * copied first, beside the cell, under a name of its own, and one sentence says where it is
 * (autosave_aside_say, xschem.tcl).
 * WHICH FILE (backup_aside_due()): a plain file that holds something, that is not this window's
 * own (xctx->backup_owned, while the file still is the one this window wrote: issue 2300) nor
 * held by a window or tab of this session (`xschem backup mine`:
 * backup_held_by_a_window()), that is newer than the cell's file or stands beside a cell with no
 * file (what the offer asks about: xschem_recover_backup, xschem.tcl), and about which the
 * question was not answered in this window (backup_answer_note()): an answer is the user's
 * word, and the box says what the first edit does after Cancel. Never while a sheet is being
 * taken from the file itself (load_backup_as(): the sheet IS those bytes).
 * THE NAME (backup_keep_aside()): /p/cell~.sch -> /p/cell_unsaved_<date>_<time>.sch, the date and
 * time being the autosave file's own (the earlier session's last edit). It keeps the extension,
 * so File > Open lists it and opens it as a sheet; it has no `~`, so nothing takes it for an
 * autosave file, offers it or removes it (backup_file_name() builds no such name); it begins
 * with the cell's name, so it stands beside the cell in a list. The file is made new and never
 * written over: a name that is taken by a file with the same bytes is that copy already (an
 * edit tried again after a write that failed), a name taken by anything else gets _2, _3...
 * It is as readable as the autosave file was, never more. Nothing in xschem removes it.
 * WHERE NO COPY CAN BE MADE, ONE WAY: the kept name and its _2
 * to _99 all taken, a file that cannot be read, a name too long, a copy cut short, no room, and
 * a folder that takes no new file: the earlier file is left as it is, this edit's autosave
 * write is refused (backup_aside_refused()), and one sentence says so with the cause and the
 * cure (autosave_failed_words, xschem.tcl; said once for the file and the cause, as every
 * refused autosave write is). No EDIT destroys that work, and no SAVE: a real save tries the
 * copy again and, where it still cannot be made, leaves the file and says so (issue 2300:
 * save_backup_done()). The save has then made the cell newer than that file; the window notes
 * which file it left (xctx->backup_left_st), and while the file under the name is still that
 * one it stays what it was before the save: the next edit's autosave write is refused in the
 * same way and the next save leaves it again (backup_aside_due()). Nothing of this window
 * touches the file until it is moved away or removed; the next edit after that is autosaved
 * as ever. So the sentence names moving the file away and says what the save does. (The
 * folder that takes no new file used to be written in place, with a sentence that the work
 * was gone; a save used to remove the file by its name, whoever wrote it.)
 * NEWER THAN THE CELL'S FILE is asked of the cell's time AS THIS WINDOW READ IT: see
 * backup_aside_due().
 * THE FILE THAT WAS ANSWERED ABOUT is known by its device, inode, size, time of writing and
 * time of change (backup_answer_note()): one of the same size written in the same second is
 * another file.
 * doc/claude/issues/2291-*.md */
static const char *backup_why_of(int e); /* asked by backup_keep_aside() for the cause "full" */
static char backup_aside_name[PATH_MAX]; /* the copy the last backup_keep_aside() made or found */
static char backup_aside_wanted[PATH_MAX]; /* the first name backup_keep_aside() tried: for the refusal's words */
static const char *backup_aside_why = "keep-other"; /* why the last backup_keep_aside() made no copy */

/* `xschem backup answered`: the question was answered in this window about the autosave file
 * beside the sheet on screen, and the file still is what was offered (xschem_recover_backup,
 * xschem.tcl): what the file is now is noted. A file that is gone leaves no note. */
void backup_answer_note(void)
{
  char bak[PATH_MAX];
  const char *name = xctx->sch[xctx->currsch];
  struct stat sb;

  xctx->backup_answered_known = 0;
  if(!name || !name[0] || !backup_file_name(bak, S(bak), name) || stat(bak, &sb)) return;
  xctx->backup_answered_known = 1;
  xctx->backup_answered_st = sb;
  xctx->backup_answered_nsec = backup_stat_nsec(&sb);
}

/* 1 when the file under `bak` (sb: what it is now) is to be kept aside before this window writes
 * its sheet into it, or before a save of this window removes it; cellfile: the cell it stands
 * beside. Reads only.
 * ISSUE 2300: "THIS WINDOW'S OWN" IS WHAT THE FILE IS, NOT ITS NAME. A file under the name this
 * window wrote last (xctx->backup_owned) was this window's whatever stood there: with a second
 * xschem on the same sheet, which writes the same name, that session's unsaved work was
 * written over at this window's next edit, nothing kept, nothing said. The file is this
 * window's only while it still is the one noted after this session's last write of it
 * (backup_is_as_noted(): device, inode, size, time of writing); one that is not was written by
 * somebody else since, and is kept aside like any file this window was never asked about,
 * whatever a window of this session says of the name and whatever its time is (it was written
 * after this window's own). A name whose file this window could not vouch for at its last
 * write (a write in place that failed: backup_owned_known is 0) is as before: this window's.
 * THE BYTES DECIDE: a file under the name that is no longer the one noted and holds the very
 * bytes this session wrote last (backup_holds_noted_bytes(): a touch, a restore, a tool that
 * writes the same bytes again) is this window's own: nothing is kept, nothing is said, and
 * the note is renewed. Only then is the file read; the look of every other edit is one stat().
 * A FILE THAT A SAVE OF THIS WINDOW LEFT because no copy of it could be made
 * (xctx->backup_left_st, save_backup_done()) is due while it still is that file, though the
 * save has made the cell newer than it: the copy is tried again at every edit and every save,
 * and while it cannot be made the file is not written into and not removed.
 * `disk` (a Save as: the file under the new name is not the one this window read): "newer than
 * the cell's file" is asked of that file's time on the disk.
 * Reads only, but for the note it renews. */
static int backup_aside_due(const char *bak, const char *cellfile, const struct stat *sb, int disk)
{
  struct stat cb;
  int replaced = 0; /* issue 2300: under this window's name, and no longer the file it wrote */
  int left;         /* issue 2300: the file a save of this window left, as it was left */

  if(backup_being_taken) return 0;
  if(!S_ISREG(sb->st_mode) || sb->st_size <= 0) return 0;
  if(backup_same_file(bak, xctx->backup_owned)) {
    if(!xctx->backup_owned_known || backup_is_as_noted(bak)) return 0;
    if(backup_holds_noted_bytes(bak, sb)) return 0;
    replaced = 1;
  }
  if(!replaced && backup_held_by_a_window(bak)) return 0;
  left = xctx->backup_left_known && sb->st_dev == xctx->backup_left_st.st_dev &&
         sb->st_ino == xctx->backup_left_st.st_ino && sb->st_size == xctx->backup_left_st.st_size &&
         sb->st_mtime == xctx->backup_left_st.st_mtime && backup_stat_nsec(sb) == xctx->backup_left_nsec;
  /* ISSUE 2291: "newer than the cell's file" is asked of the cell's time AS THIS WINDOW
   * READ IT (xctx->time_last_modify, the figure callback() compares the file's time with), where
   * the window has one. A file that gets the time of NOW under the open sheet (a touch, a
   * checkout, another program's save) is newer than any file an earlier session left; callback()
   * marks the sheet changed at the next event, and the write that follows used to read "the
   * cell is newer" here and kept nothing: the earlier work was written over with no edit made.
   * cellfile is the sheet of this window (write_backup()'s name), whose time that field holds.
   * Where the window has no time of it (0: a sheet that had no file when it was read) the
   * file's time on the disk is asked, as before. Issue 2301: every load notes the time, a
   * quiet one too (load_schematic(): a quiet walk, go_back(2), and `xschem load -noundoreset`
   * used to leave 0 here, and a file that got the time of NOW before the first edit made the
   * earlier work "older"). A file that was older than the cell when the sheet was read is
   * still not kept. */
  if(!replaced && !left && !stat(cellfile, &cb)) {
    time_t t = (!disk && xctx->time_last_modify) ? xctx->time_last_modify : cb.st_mtime;
    if(t >= sb->st_mtime) return 0;
  }
  if(xctx->backup_answered_known && sb->st_dev == xctx->backup_answered_st.st_dev &&
     sb->st_ino == xctx->backup_answered_st.st_ino && sb->st_size == xctx->backup_answered_st.st_size &&
     sb->st_mtime == xctx->backup_answered_st.st_mtime &&
     backup_stat_nsec(sb) == xctx->backup_answered_nsec &&
     /* ...and its change time: a file written again with the same size, its time of writing
      * set back to the same second (a copy that keeps its times), is not the file answered about */
     sb->st_ctime == xctx->backup_answered_st.st_ctime &&
     backup_stat_cnsec(sb) == backup_stat_cnsec(&xctx->backup_answered_st)) return 0;
  return 1;
}

/* the n bytes into a file made new under `name`, as readable as `like` and never more. 1: the
 * file holds them. -1: the name is taken, nothing was touched. 0: it could not be made or
 * written and is not there (errno says why). */
static int backup_aside_write(const char *name, const char *bytes, size_t n, const struct stat *like)
{
  FILE *fd;
  int ok = 1, e = 0;
#ifdef __unix__
  int bits = (int)(like->st_mode & 0777) | S_IRUSR | S_IWUSR;
  int d = open(name, O_WRONLY | O_CREAT | O_EXCL | O_NOFOLLOW, S_IRUSR | S_IWUSR);
  if(d < 0) return errno == EEXIST ? -1 : 0;
  if(fchown(d, (uid_t)-1, like->st_gid)) bits &= ~(S_IRWXG | S_IRWXO);
  if(fchmod(d, (mode_t)bits)) { /* it keeps the bits it was made with: its owner alone */ }
  if(!(fd = fdopen(d, "wb"))) { e = errno; close(d); xunlink(name); errno = e; return 0; }
#else
  struct stat xb;
  (void)like;
  if(!stat(name, &xb)) return -1;
  if(!(fd = fopen(name, "wb"))) return 0;
#endif
  if(n && fwrite(bytes, 1, n, fd) != n) { ok = 0; e = errno; }
  if(fflush(fd) && ok) { ok = 0; e = errno; }
  if(fclose(fd) && ok) { ok = 0; e = errno; }
  if(!ok) { xunlink(name); errno = e; return 0; }
  return 1;
}

/* 1 when the file under `name` holds exactly these n bytes */
static int backup_aside_same(const char *name, const char *bytes, size_t n)
{
  struct stat sb;
  FILE *fd;
  char *buf;
  int same;

  if(stat(name, &sb) || !S_ISREG(sb.st_mode) || (size_t)sb.st_size != n || !(fd = fopen(name, "rb"))) return 0;
  buf = my_malloc(_ALLOC_ID_, n + 1);
  same = (fread(buf, 1, n, fd) == n && !memcmp(buf, bytes, n));
  fclose(fd);
  my_free(_ALLOC_ID_, &buf);
  return same;
}

/* The copy of the file under `bak`, as that file is at this moment (it is looked at again here,
 * right before it is read: the write that follows replaces what is there now). 1:
 * backup_aside_name holds its bytes. 0: no copy could be made (errno says why, 0 when the
 * system said nothing); `bak` was only read. */
static int backup_keep_aside(const char *bak)
{
  const char *tilde = strrchr(bak, '~'); /* the one backup_file_name() put before the extension */
  char stamp[40], tail[80];
  struct stat now;
  const struct stat *sb = &now;
  time_t t;
  struct tm *tm;
  size_t n, stem;
  char *bytes;
  FILE *fd;
  int i, r = 0, e = 0;

  backup_aside_name[0] = '\0';
  backup_aside_wanted[0] = '\0';
  backup_aside_why = "keep-other";
  if(stat(bak, &now)) return 0;
  t = now.st_mtime;
  tm = localtime(&t);
  n = (size_t)now.st_size;
  if(!tilde || !tm || !strftime(stamp, S(stamp), "%Y%m%d_%H%M%S", tm)) { errno = 0; return 0; }
  stem = (size_t)(tilde - bak);
  if(!(fd = fopen(bak, "rb"))) { backup_aside_why = "keep-unread"; return 0; }
  bytes = my_malloc(_ALLOC_ID_, n + 1);
  if(fread(bytes, 1, n, fd) != n || ferror(fd)) {
    e = errno; fclose(fd); my_free(_ALLOC_ID_, &bytes); errno = e;
    backup_aside_why = "keep-unread";
    return 0;
  }
  fclose(fd);
  for(i = 1; i < 100; ++i) {
    if(i == 1) my_snprintf(tail, S(tail), "_unsaved_%s%s", stamp, tilde + 1);
    else my_snprintf(tail, S(tail), "_unsaved_%s_%d%s", stamp, i, tilde + 1);
    if(stem + strlen(tail) + 1 > S(backup_aside_name)) { r = 0; e = ENAMETOOLONG; break; }
    memcpy(backup_aside_name, bak, stem);
    strcpy(backup_aside_name + stem, tail);
    if(i == 1) my_strncpy(backup_aside_wanted, backup_aside_name, S(backup_aside_wanted));
    r = backup_aside_write(backup_aside_name, bytes, n, sb);
    e = errno;
    if(r < 0 && backup_aside_same(backup_aside_name, bytes, n)) r = 1; /* that copy is there already */
    if(r >= 0) break;
    e = EEXIST;
  }
  my_free(_ALLOC_ID_, &bytes);
  if(r != 1) {
    /* the cause, for the one sentence of the refusal (autosave_failed_words, xschem.tcl) */
    if(r < 0) backup_aside_why = "keep-taken";            /* the name and its _2 to _99 */
    else if(e == ENAMETOOLONG) backup_aside_why = "keep-long";
    else if(e == EACCES || e == EPERM || e == EROFS) backup_aside_why = "keep-folder";
    else if(!strcmp(backup_why_of(e), "full")) backup_aside_why = "keep-full";
    else backup_aside_why = "keep-other";                 /* a copy cut short: no half file is left */
    backup_aside_name[0] = '\0';
    errno = e;
    return 0;
  }
  return 1;
}

/* the one sentence, after the write that replaced the file: where the earlier work is now. The
 * answer of the command under way is kept. Issue 2300: `how` is what took the file's place:
 * "edit" (write_backup()) or "save" (save_backup_done()); the words follow it
 * (::autosave_aside_how, autosave_aside_words, xschem.tcl). */
static void backup_aside_say(const char *cellfile, const char *how)
{
  Tcl_Obj *saved = Tcl_GetObjResult(interp);

  Tcl_IncrRefCount(saved);
  tclsetvar("autosave_aside_how", how);
  tclsetvar("autosave_aside_cell", cellfile ? cellfile : "");
  tclsetvar("autosave_aside_file", backup_aside_name);
  tcleval("if {[info procs autosave_aside_say] ne {}} "
          "{catch {autosave_aside_say $autosave_aside_cell $autosave_aside_file}}");
  Tcl_SetObjResult(interp, saved);
  Tcl_DecrRefCount(saved);
}

/* issue 1974: did the last write_backup() TRY to write and fail (1), or write, or have nothing
 * to write (0)? Its answer 0 alone cannot tell a write that failed from a write that was not
 * wanted (the autosave off, a load under way, a name with no autosave file). Read by
 * set_modify() (actions.c), which says one sentence at the first edit whose autosave failed. */
static int backup_write_failed = 0;
int backup_last_write_failed(void) { return backup_write_failed; }

/* ISSUE 1992: AND WHY IT FAILED, AS IT WAS MEASURED AT THE CALL THAT FAILED. The sentence of the
 * first edit whose autosave failed gave two causes whatever had happened ("the disk is full, or
 * the folder takes no file"), also for an autosave file that was itself read-only in a folder
 * that takes files. The cause is noted where the write gives up:
 *   file    the autosave file is there and cannot be written (read-only);
 *   folder  the folder takes no new file, and there is no autosave file to write into (or the
 *           file system is read-only);
 *   full    the system answered "no space" or a quota, at the making of the hidden file, at the
 *           write, the flush or the close;
 *   other   anything else; backup_last_write_sys() is what the system said, when it said
 *           something.
 * Read by set_modify() (actions.c) for autosave_failed_say (xschem.tcl). */
static const char *backup_write_why = "";
static int backup_write_errno = 0;
const char *backup_last_write_why(void) { return backup_write_why; }
const char *backup_last_write_sys(void) { return backup_write_errno ? strerror(backup_write_errno) : ""; }

static int backup_failed(const char *why, int e)
{
  backup_write_failed = 1;
  backup_write_why = why;
  backup_write_errno = e;
  return 0;
}

/* the cause of a write, a flush, a close or a rename that failed, from what the system said */
static const char *backup_why_of(int e)
{
  if(e == ENOSPC) return "full";
#ifdef EDQUOT
  if(e == EDQUOT) return "full";
#endif
  if(e == EROFS) return "folder";
  return "other";
}

/* issue 1992: a cause that was said for this file and still holds is not said again after
 * each save: a folder or a link under the autosave file's name stays there when a save cannot
 * take it away, and the sentence came back at the first edit after every save. Remembered per
 * window (xctx->backup_said_path, xctx->backup_said_why). Read by
 * set_modify() (actions.c). A good write of the file forgets it, and so does the opening of a
 * sheet (load_schematic()). */
static int backup_write_repeat = 0;
int backup_last_write_repeat(void) { return backup_write_repeat; }

static int backup_failed_once(const char *why, const char *bak)
{
  backup_write_repeat = !strcmp(xctx->backup_said_path, bak) && !strcmp(xctx->backup_said_why, why);
  my_strncpy(xctx->backup_said_path, bak, S(xctx->backup_said_path));
  my_strncpy(xctx->backup_said_why, why, S(xctx->backup_said_why));
  return backup_failed(why, 0);
}

/* ISSUE 2291: NO COPY OF AN EARLIER SESSION'S FILE COULD BE MADE
 * (backup_keep_aside() answered 0): that file is left as it is and this edit's autosave write is
 * refused. The cause is the one backup_keep_aside() noted (keep-taken, keep-unread, keep-long,
 * keep-folder, keep-full, keep-other); e is what the system said; the first name that was tried
 * goes to Tcl for the words (::autosave_aside_wanted). Said once for this file and cause, by
 * set_modify() as for every refused autosave write (autosave_failed_say, xschem.tcl). */
static int backup_aside_refused(const char *bak, int e)
{
  int r;

  tclsetvar("autosave_aside_wanted", backup_aside_wanted);
  r = backup_failed_once(backup_aside_why, bak);
  backup_write_errno = e;
  return r;
}

/* ISSUE 1990: THE AUTOSAVE FILE AND ITS HIDDEN FILE TAKE THE PERMISSION BITS OF THE CELL. They
 * were made with the bits any new file gets: beside a cell that only its owner may read stood
 * an autosave file of the unsaved sheet that everybody could read. Now, when a plain file stands
 * under the cell's name at the moment of the write, the hidden file is made readable by its
 * owner alone, is given the cell's GROUP and then the cell's read, write and execute bits
 * before a byte goes in (part_open_new()), and keeps them through the rename. The owner's own
 * read and write bits are always there: the autosave file of a cell of mode 444 is 644, never
 * a file this session could not write at the next edit. Where the cell's group cannot be given
 * (the user is not in it), the group's and the others' bits are left off: the file is never
 * readable by more people than the cell. A cell that has no file yet: the bits any new file
 * gets, as before. The owner is not touched. No edit is stopped for any of this. A file that
 * is written in place (a folder that takes no new file; a file that is not this window's and
 * stays the file it is) gets group and bits too where it is this user's file (backup_give()).
 *
 * NO LINK IS FOLLOWED UNDER THE AUTOSAVE FILE'S OWN NAME. A symbolic link that stood under
 * `cell~.sch` was written through: the file it led to took the sheet, and when it led to the
 * cell itself the SAVED cell took the unsaved edit, with no save asked for. Now:
 *   - a link that leads to a file and that this window did not put its own file under (it
 *     stands there at this window's first write) is not this window's file: it stays (issue
 *     1974's rule), nothing is written through it, and the write answers the cause `link`;
 *   - a link that leads nowhere, or that stands where this window's own file stood, is
 *     replaced by the rename of the hidden file, which follows nothing;
 *   - nothing is written in place while a link stands under the name (a folder that takes no
 *     new file): the cause `link`.
 * A folder under the name answers the cause `dir` before anything is tried. */
int write_backup(void)
{
  char bak[PATH_MAX];
  char part[PATH_MAX];
  FILE *fd;
  const char *name;
  struct stat sb;
  const struct stat *like = NULL; /* issue 1990: the cell's file, when one is there */
  int bits = 0;                   /* ...and the bits the autosave file is to have */
  int ok = 1, exists, beside, werr = 0;
  int keep; /* issue 1974: a file that is there and is not this window's stays that file */
  int islink = 0; /* issue 1990: a symbolic link stands under the autosave file's name */
  int nogroup = 0;
  int aside = 0; /* issue 2291: 1 an earlier session's file is kept aside before it is written into */
  int norefuse = 1; /* issue 2291: 0 no copy of that file could be made: the write is refused */
  Part_id id;
#ifdef __unix__
  struct stat cb;
#endif

  backup_write_failed = 0;
  backup_write_why = "";
  backup_write_errno = 0;
  backup_write_repeat = 0;
  id.known = 0;
  id.fd = -1; /* issue 2219 */
  xctx->backup_carried = 0; /* issue 1992: from here on the sheet holds an edit of its own */
  xctx->backup_shared = 0;  /* issue 2040: the same; write_backup_leaving() keeps it */
  if(xctx->no_autosave) return 0; /* e.g. during load: not a user edit */
  if(!tclgetboolvar("autosave_backup")) return 0;
  name = xctx->sch[xctx->currsch];
  if(!name || !name[0]) return 0;
  /* Back up even when 'name' has no on-disk file yet (an untitled buffer): the backup
   * holds UNSAVED content, so whether the base file exists is irrelevant -- and descend
   * relies on it (go_back restores the parent from cellName~.sch). Skipping untitled here
   * lost the whole top level on descend+ascend from a new/pasted-into canvas (issue 0060). */
  if(!backup_file_name(bak, S(bak), name)) return 0;
  exists = !stat(bak, &sb);
#ifdef __unix__
  if(!stat(name, &cb) && S_ISREG(cb.st_mode)) {
    like = &cb;
    bits = (cb.st_mode & 0777) | S_IRUSR | S_IWUSR;
  }
  islink = name_is_link(bak);
  if(islink) {
    if(exists && strcmp(bak, xctx->backup_owned)) {
      dbg(0, "write_backup(): a link stands under %s; not written\n", bak);
      return backup_failed_once("link", bak);
    }
    exists = 0; /* nothing of it is followed: the rename below takes its place */
  }
  if(exists && S_ISDIR(sb.st_mode)) {
    dbg(0, "write_backup(): a folder stands under %s; not written\n", bak);
    return backup_failed_once("dir", bak);
  }
#endif
  /* issue 2291: a file an earlier session left, never asked about (backup_aside_due()): its
   * bytes are kept aside before this window's sheet goes into it, below */
  aside = exists && backup_aside_due(bak, name, &sb, 0);
  /* beside: the sheet goes to a part file, where the name fits. Renamed over the autosave file
   * when there is none yet or it is this window's own. ISSUE 1974: a file that is
   * there and is NOT this window's (keep) used to be written in place at once, which emptied
   * it first: on a full disk another session's autosave file was cut. It takes the part file
   * too now, and the bytes of the whole part file are put into it (never renamed over: issue
   * 1958's rule stands) */
  /* issue 2300: a file under this window's name that another session wrote since (aside) is
   * not this window's either: its bytes are kept first and it stays the file it is */
  beside = backup_part_name(part, S(part), bak);
  keep = beside && exists && (strcmp(bak, xctx->backup_owned) || aside);
  if(beside && exists && !file_writable(bak)) {
    int e = errno;
    dbg(0, "write_backup(): cannot open %s for write\n", bak);
    return backup_failed(e == EROFS ? "folder" : "file", e);
  }
  fd = NULL;
  /* a folder that takes no new file (not writable) while the autosave file itself can be opened:
   * the write is made in place, as it was before this issue and with its limit (what worked
   * there keeps working; a write that fails there can cut the file). Issue 1974: only when the
   * system says it is the folder (EACCES, EPERM, EROFS) or the name (ENAMETOOLONG). Any other
   * answer, a disk with no room for one more name first of all, leaves the autosave file as it
   * is: it went in place too, and an edit cut the file of the last good write */
  if(beside && !(fd = part_open_new(part, like, bits, &id, &nogroup))) {
    int e = errno;
    if(e == EACCES || e == EPERM || e == EROFS || e == ENAMETOOLONG) {
      beside = 0;
      keep = 0;
    } else {
      dbg(0, "write_backup(): cannot make %s (%s); %s is as it was\n", part, strerror(e), bak);
      xctx->backup_ahead = 1; /* the sheet is ahead of that file */
      return backup_failed(backup_why_of(e), e);
    }
  }
  if(!fd) {
    /* in place, through the name: never while a link stands under it (issue 1990) */
    if(islink) {
      dbg(0, "write_backup(): a link stands under %s; not written in place\n", bak);
      return backup_failed_once("link", bak);
    }
    /* issue 2291: a folder that takes no new file takes no copy either.
     * The earlier file is left as it is and this edit's autosave write is refused, as wherever
     * no copy can be made: nothing was opened or written on this road so far */
    if(aside && !backup_keep_aside(bak)) return backup_aside_refused(bak, errno);
#ifdef __unix__
    {
      /* opened ONCE, a link not followed; looked at, cut and given its group and bits through
       * the descriptor (this user's own file); nothing by the name after the open */
      struct stat ib;
      int d = open(bak, O_WRONLY | O_CREAT | O_NOFOLLOW, like ? (S_IRUSR | S_IWUSR) : 0666);
      if(d < 0 && errno == ELOOP) {
        dbg(0, "write_backup(): a link stands under %s; not written in place\n", bak);
        return backup_failed_once("link", bak);
      }
      if(d >= 0 && (fstat(d, &ib) || !S_ISREG(ib.st_mode))) { close(d); d = -1; errno = 0; }
      if(d >= 0 && ftruncate(d, 0)) { int e = errno; close(d); d = -1; errno = e; }
      if(d >= 0 && like && ib.st_uid == geteuid()) {
        int b = bits;
        if(ib.st_gid != like->st_gid && fchown(d, (uid_t)-1, like->st_gid)) b &= ~(S_IRWXG | S_IRWXO);
        if(fchmod(d, (mode_t)b)) { /* it keeps its bits */ }
      }
      if(d >= 0 && !(fd = fdopen(d, "w"))) { int e = errno; close(d); errno = e; }
    }
#else
    fd = fopen(bak, "w");
#endif
    if(!fd) {
      int e = errno;
      dbg(0, "write_backup(): cannot open %s for write\n", bak);
      return backup_failed(exists ? (e == EROFS ? "folder" : "file") :
                           (e == EACCES || e == EPERM || e == EROFS) ? "folder" : backup_why_of(e), e);
    }
  }
  errno = 0;
  write_xschem_file(fd);
  /* issue 1992: the cause is what the system said at the call that failed. A write that failed
   * inside write_xschem_file() is seen here only afterwards, and the errno may be another
   * call's by then: it is taken only when it says "no space" or a quota, which nothing but a
   * write that found no room leaves behind. The flush and the close are asked right away. A
   * write whose cause is not known is said without one. */
  if(ferror(fd)) { ok = 0; if(!strcmp(backup_why_of(errno), "full")) werr = errno; }
  if(fflush(fd)) { ok = 0; if(!werr) werr = errno; }
  if(fclose(fd)) { ok = 0; if(!werr) werr = errno; }
  /* issue 1990: the name must still be the file that was made here before it is read back or
   * takes the autosave file's place (part_is_ours()) */
  if(beside && ok && !part_is_ours(part, &id)) { ok = 0; werr = 0; }
  /* issue 2219: the look is done (or not wanted): the made file is let go on every road from
   * here, before its bytes are put in place or it is removed */
  part_id_done(&id);
  if(beside && ok && keep) {
    /* issue 1974: the whole part file's bytes into the file that is not this window's */
    /* issue 1990: ...opened once, no link followed; this user's own file gets the cell's group
     * and bits through the descriptor (part_bytes_in_place()). It is this window's from here on */
    /* issue 2291: ...after its bytes were kept aside, when it is an earlier session's that was
     * never asked about. No copy (no room, no name): the file stays as it is and the write
     * failed, as a part file that failed */
    int r = (aside && !backup_keep_aside(bak)) ? -2 : part_bytes_in_place(part, bak, 1, like, bits);
    if(r > 0) {
      beside = 0;                            /* written: the good way out below */
    }
    else if(r == -2) { ok = 0; werr = errno; aside = 0; norefuse = 0; } /* issue 2291: refused, below */
    else if(r < 0) { ok = 0; werr = errno; beside = 0; } /* cut: as a write in place that failed, below */
    else { ok = 0; aside = 0; }              /* not touched: as a part file that failed */
  }
  if(beside) {
    if(ok) {
#ifndef __unix__
      if(exists) xunlink(bak); /* a rename onto a file that exists fails there */
#endif
      if(rename(part, bak)) ok = 0;
      if(!ok) werr = errno; /* issue 1992: what the system said, for the sentence */
    }
    if(!ok) {
      dbg(0, "write_backup(): the write of %s failed; %s is as it was\n", part, bak);
      xunlink(part); /* never left behind: the autosave file is the one of the last good write */
      xctx->backup_ahead = 1; /* the sheet is ahead of that file */
      if(!norefuse) return backup_aside_refused(bak, werr); /* issue 2291: no copy, no write */
      return backup_failed(backup_why_of(werr), werr);
    }
  }
  if(!ok) dbg(0, "write_backup(): the write of %s failed\n", bak);
  if(!ok) backup_failed(backup_why_of(werr), werr);
  if(ok) xctx->backup_said_path[0] = '\0'; /* issue 1992: what was said for this file is over */
  /* issue 2174: ...and a refusal's line about this file that the status line still holds
   * comes down: the file is written again, and the way down can be made again */
  if(ok) statusmsg_refusal_down(STATUSMSG_REFUSAL_AUTOSAVE | STATUSMSG_REFUSAL_DOWN);
  /* issue 1952: the editor remembers whether the file holds the sheet. A write in place that
   * failed after the open left a cut file: the sheet is ahead of it. (A file that could not be
   * opened is as it was; set_modify() notes the edit it does not hold.) */
  xctx->backup_ahead = ok ? 0 : 1;
  /* Remember the PATH we just wrote, so every later unlink is of a file this
   * session demonstrably produced. A "~" we never wrote is a previous session's
   * crash recovery and is not ours to delete (issue 1486). One slot: writing a
   * second backup stops tracking the first, which can leave a stray "~" but can
   * never delete someone else's. */
  /* issue 1958, second pass: a good write that makes the file this window's also clears what a
   * killed process left beside it (backup_part_sweep()) */
  if(ok && strcmp(bak, xctx->backup_owned)) backup_part_sweep(bak);
  /* issue 1980: a file this write did not make is not vouched for (backup_note_identity()) */
  if(!ok && strcmp(bak, xctx->backup_owned)) xctx->backup_owned_known = 0;
  my_strncpy(xctx->backup_owned, bak, S(xctx->backup_owned));
  if(ok) backup_note_identity(bak);
  dbg(1, "write_backup(): wrote %s\n", bak);
  if(aside) backup_aside_say(name, "edit"); /* issue 2291: the file was written into: where its bytes are now */
  return ok;
}

/* ISSUE 1956: the write of a moment that LEAVES the sheet (the user's own way down,
 * descend_carry_check(); `xschem backup write`, which the quiet walks, ASE-L's trips and the open
 * in a new window call before they go): the same file, the same checks, without what is in hand
 * (in_hand_begin(), above the writers). */
int write_backup_leaving(void)
{
  int r;
  int shared = xctx->backup_shared; /* issue 2040: leaving a sheet is no edit of it */
  /* issue 2076: THE MARK GOES ONLY AFTER A WRITE THAT WORKED. write_backup() takes off the mark
   * of a sheet that was taken from another tab's file (xctx->backup_carried, issue 1992)
   * before it knows whether it can write. For an edit that is right: the sheet then holds an
   * edit of its own. A write of a moment that leaves the sheet is no edit: when it fails (a
   * walk tried in the tab a door opened beside a file that cannot be written) the mark stays,
   * and the next way down from that tab still names the file, not the other tab. */
  int carried = xctx->backup_carried;
  in_hand_begin();
  r = write_backup();
  backup_skip_in_hand = 0;
  xctx->backup_shared = shared;
  if(!r) xctx->backup_carried = carried;
  return r;
}

/* Remove the current cell's "~" backup file (after a real save, or when the
 * buffer returns to a clean state). No-op if it does not exist.
 * UNCONDITIONAL on purpose: `xschem backup remove` is an explicit instruction, and a real
 * save commits the content. Issue 2300: the save comes here through save_backup_done()
 * (below), which first keeps aside a file this window did not write and was never asked
 * about, and leaves it where no copy can be made. The ownership-checked variants below are for
 * the DISCARD paths, where deleting a "~" we did not write is data loss (1486). */
void remove_backup(void)
{
  char bak[PATH_MAX];
  const char *name = xctx->sch[xctx->currsch];
  if(!name || !name[0]) return;
  if(!backup_file_name(bak, S(bak), name)) return;
  xunlink(bak);
  level_backup_removed_here(bak); /* issue 1999 */
  backup_part_sweep(bak); /* issue 1958: and what a killed process left beside it */
  /* only that path stops being ours -- a backup we wrote for a DIFFERENT cell
   * (an ancestor level, or the untitled buffer we edited before opening this one)
   * is still ours and must stay tracked. */
  if(!strcmp(bak, xctx->backup_owned)) xctx->backup_owned[0] = '\0';
}

/* ISSUE 2300: A REAL SAVE DOES NOT REMOVE UNSEEN AN AUTOSAVE FILE THIS WINDOW DID NOT WRITE AND
 * WAS NEVER ASKED ABOUT. save_schematic() removed the autosave file beside the saved cell by
 * its NAME (remove_backup()), whoever wrote it: with the autosave switched off an earlier
 * session's newer file went at the next File > Save with nothing kept and nothing said (with
 * the autosave on the first edit has kept it aside by then, issue 2291), and so did the file a
 * second xschem on the same sheet wrote after this window's last edit.
 * save_backup_look(): BEFORE the save writes the cell (the cell's time as this window read it
 * is still the one to compare with), the question the first edit asks (backup_aside_due()).
 * `disk`: a Save as, where the file under the new name is not the one this window read. A link
 * under the name is not looked at: the save removes the link, what it leads to stays.
 * save_backup_done(): after the write that worked, in the place of remove_backup(). The file
 * is looked at again; one that came or was written again while the cell was written is
 * another session's too. A file that is due is kept aside first, as the first edit keeps it
 * (backup_keep_aside(): the same name, never written over), then removed, and the sentence of
 * a kept file says so (backup_aside_say(), "save"). A file that holds the very bytes this save
 * has just written into the cell is never kept: that work is in the cell. WHERE NO COPY CAN BE
 * MADE THE FILE IS LEFT: nothing is removed, this window gives up the name and notes which
 * file it left (xctx->backup_left_st), and one sentence says so with the cause
 * (autosave_left_say, xschem.tcl), once for that file and that cause. While the file under
 * the name is still that one, the next save leaves it again and no edit of this window writes
 * into it (backup_aside_due()): the edit's autosave write is refused as issue 2291 refuses it
 * where no copy can be made, until the file is moved away or removed. Every other file goes at
 * the save as before: this window's own, one the question was answered about, one a tab of
 * this session holds, one that is older than the cell or empty.
 * THE SAVE'S TWO SENTENCES STAY WHEN THE SESSION ENDS AT THAT SAVE (a Quit, a close, each
 * answered Yes): they go to the terminal too, with a display as without one
 * (autosave_save_terminal, xschem.tcl), and into the session log as a comment
 * (save_backup_log()), where the Command window and the status line go with the window.
 * doc/claude/issues/2300-*.md */
typedef struct {
  int due;        /* the file is to be kept aside before it goes */
  int there;      /* a file stood under the name before the cell was written, and what it was: */
  struct stat st;
  long nsec;
} Save_backup_look;

static void save_backup_look(const char *schname, int disk, Save_backup_look *lk)
{
  char bak[PATH_MAX];

  lk->due = 0;
  lk->there = 0;
  if(!schname || !backup_file_name(bak, S(bak), schname)) return;
#ifdef __unix__
  if(name_is_link(bak)) return;
#endif
  if(stat(bak, &lk->st)) return;
  lk->there = 1;
  lk->nsec = backup_stat_nsec(&lk->st);
  lk->due = backup_aside_due(bak, schname, &lk->st, disk);
}

/* 1 when the file `bak` (sb: what it is) holds, byte for byte, what stands in `cellfile` */
static int backup_bytes_are_the_cells(const char *bak, const struct stat *sb, const char *cellfile)
{
  struct stat cb;
  FILE *fa, *fb;
  char *ba, *bb;
  size_t n = (size_t)sb->st_size;
  int same;

  if(stat(cellfile, &cb) || !S_ISREG(cb.st_mode) || cb.st_size != sb->st_size) return 0;
  if(!(fa = fopen(bak, "rb"))) return 0;
  if(!(fb = fopen(cellfile, "rb"))) { fclose(fa); return 0; }
  ba = my_malloc(_ALLOC_ID_, n + 1);
  bb = my_malloc(_ALLOC_ID_, n + 1);
  same = (fread(ba, 1, n, fa) == n && fread(bb, 1, n, fb) == n &&
          fgetc(fa) == EOF && fgetc(fb) == EOF && !memcmp(ba, bb, n));
  fclose(fa);
  fclose(fb);
  my_free(_ALLOC_ID_, &ba);
  my_free(_ALLOC_ID_, &bb);
  return same;
}

/* the sentence a save has just said (the Tcl variable `var`), into the session log as a comment.
 * Written without its mirror in the Command window, which holds the sentence already, and
 * without telling the door's wrapper that the door has logged itself (the save's own line is
 * still to come), as the note of a save over another tab's save is (issue 2096). */
static void save_backup_log(const char *var)
{
  int logged = actionlog_cmd_logged;
  const char *said = tclgetvar(var);

  if(said && said[0]) log_action_noecho("# %s", said);
  actionlog_cmd_logged = logged;
}

/* ISSUE 2300: THE FILE A SAVE LEFT STAYS WORK NOT YET ASKED ABOUT, FOR EVERY WINDOW AND SESSION.
 * The save has just written the cell, so the file it left was OLDER than the cell from then
 * on, and "older than the cell" is how every other window and every later session tells a
 * file that is done with (backup_aside_due(); the question at a start and at an open,
 * xschem_recover_backup, xschem.tcl). Only the window that left the file knew better: a second
 * tab's first edit wrote over the file with no word, and so did the next session, which was
 * not asked about it either. The file left therefore gets a time one second after the saved
 * cell's: both places compare whole seconds and take only a file that is NEWER for work to
 * ask about. Its bytes are not touched and its time of reading is kept. `sb` is read again
 * for the caller's note of the file (xctx->backup_left_st), so this window still knows the
 * file it left. The rules that exist do the rest: a start or an open asks; a first edit
 * tries the copy and, where it still cannot be made, is refused with its sentence.
 * Returns 1 when the file is newer than the cell on return; 0 when its time could not be set
 * (not this user's file, a file system that refuses): nothing else is done then, and the
 * file is safe from the window that left it only, as it was. So is the file left because
 * every kept name of its time is taken: the caller does not ask for it (save_backup_done()). */
static int backup_left_gets_save_time(const char *bak, const char *cellfile, struct stat *sb)
{
#ifdef __unix__
  struct stat cb, nb;
  struct utimbuf ut;

  if(stat(cellfile, &cb)) return 0;
  if(sb->st_mtime > cb.st_mtime) return 1;
  ut.actime = sb->st_atime;
  ut.modtime = cb.st_mtime + 1;
  if(utime(bak, &ut)) return 0;
  if(stat(bak, &nb)) return 0;
  *sb = nb;
  return nb.st_mtime > cb.st_mtime;
#else
  (void)bak; (void)cellfile; (void)sb;
  return 0;
#endif
}

static void save_backup_done(const Save_backup_look *lk)
{
  char bak[PATH_MAX];
  const char *name = xctx->sch[xctx->currsch];
  struct stat sb;
  int due = lk->due, e, again, timed;

  if(!name || !name[0] || !backup_file_name(bak, S(bak), name)) return;
#ifdef __unix__
  if(name_is_link(bak)) { xctx->backup_left_known = 0; remove_backup(); return; }
#endif
  if(stat(bak, &sb)) { xctx->backup_left_known = 0; remove_backup(); return; }
  /* looked at again, right before it goes: a file that is not the one looked at before the
   * cell was written is not this window's (nothing of this window writes one meanwhile) */
  if(!due && S_ISREG(sb.st_mode) && sb.st_size > 0 &&
     !(lk->there && sb.st_dev == lk->st.st_dev && sb.st_ino == lk->st.st_ino &&
       sb.st_size == lk->st.st_size && sb.st_mtime == lk->st.st_mtime &&
       backup_stat_nsec(&sb) == lk->nsec)) due = 1;
  /* the very bytes this save has written into the cell: that work is in the cell */
  if(due && backup_bytes_are_the_cells(bak, &sb, name)) due = 0;
  if(!due) { xctx->backup_left_known = 0; remove_backup(); return; }
  if(backup_keep_aside(bak)) {
    xctx->backup_left_known = 0;
    remove_backup();
    tclsetvar("autosave_aside_said", "");
    backup_aside_say(name, "save");
    save_backup_log("autosave_aside_said");
    return;
  }
  e = errno;
  /* no copy: the file is left where it is, its bytes untouched, and it is not this window's.
   * Which file was left is noted: while it stands as it is, no edit and no save of this window
   * touches it (backup_aside_due()). Said once for that file and that cause. It gets the time
   * of this save first (backup_left_gets_save_time()), and the note is of the file as it is
   * after that. */
  if(!strcmp(bak, xctx->backup_owned)) xctx->backup_owned[0] = '\0';
  again = xctx->backup_left_known && sb.st_dev == xctx->backup_left_st.st_dev &&
          sb.st_ino == xctx->backup_left_st.st_ino && sb.st_size == xctx->backup_left_st.st_size &&
          sb.st_mtime == xctx->backup_left_st.st_mtime && backup_stat_nsec(&sb) == xctx->backup_left_nsec &&
          !strcmp(xctx->backup_left_why, backup_aside_why);
  /* ...but not where every kept name of the file's time is taken (keep-taken): a kept copy's
   * name is made of the file's time, another time would free a name, the next edit would make
   * the copy, and what this save and the refused edit say of that file would not hold. That
   * file keeps its time. */
  timed = strcmp(backup_aside_why, "keep-taken") ? backup_left_gets_save_time(bak, name, &sb) : 0;
  xctx->backup_left_known = 1;
  xctx->backup_left_st = sb;
  xctx->backup_left_nsec = backup_stat_nsec(&sb);
  my_strncpy(xctx->backup_left_why, backup_aside_why, S(xctx->backup_left_why));
  if(!again) {
    Tcl_Obj *saved = Tcl_GetObjResult(interp);
    Tcl_IncrRefCount(saved);
    tclsetvar("autosave_aside_cell", name);
    tclsetvar("autosave_aside_wanted", backup_aside_wanted);
    tclsetvar("autosave_left_why", backup_aside_why);
    tclsetvar("autosave_left_sys", e ? strerror(e) : "");
    tclsetvar("autosave_left_timed", timed ? "1" : "0");
    tclsetvar("autosave_left_said", "");
    tcleval("if {[info procs autosave_left_say] ne {}} {catch {autosave_left_say $autosave_aside_cell}}");
    save_backup_log("autosave_left_said");
    Tcl_SetObjResult(interp, saved);
    Tcl_DecrRefCount(saved);
  }
}

/* Discard the current cell's "~" backup ONLY IF THIS SESSION WROTE IT.
 * For the "discard this buffer's edits" paths (go_back's "No"): dropping the
 * backup of edits we are throwing away is spec B8, but the buffer may never have
 * had one written -- autosave_backup off (issue 0601), a read-only suppression,
 * or a load -- and then the "~" sitting there is a previous session's crash
 * recovery. Issue 1486. */
void remove_backup_if_owned(void)
{
  char bak[PATH_MAX];
  const char *name = xctx->sch[xctx->currsch];
  if(!name || !name[0]) return;
  if(!backup_file_name(bak, S(bak), name)) return;
  remove_backup_file_if_owned(bak);
}

/* The same for a file named by the caller: issue 1980's doors note the file BEFORE the load
 * that replaces the sheet and remove it AFTER that load gave a sheet, when the sheet on screen
 * is another one (discard_backup_done(), actions.c). */
void remove_backup_file_if_owned(const char *bak)
{
  if(!bak || !bak[0]) return;
  if(strcmp(bak, xctx->backup_owned)) return; /* not ours: leave it where it is */
  /* nor while another open window or tab still relies on it (issue 1720): this context gives
   * up its claim, the file stays for the other one (backup_claimed_elsewhere(), below).
   * Issue 1980: nor a file that something else has replaced since this session wrote it
   * (backup_is_as_noted(), above): another session's edits are in it. The claim is given up. */
  if(!backup_claimed_elsewhere(bak) && backup_is_as_noted(bak)) {
    xunlink(bak);
    level_backup_removed_here(bak); /* issue 1999 */
    backup_part_sweep(bak);
  }
  xctx->backup_owned[0] = '\0';
}

/* Issue 1978: WOULD remove_backup_if_owned() TAKE THE CURRENT CELL'S "~" OFF THE DISK NOW? The
 * same tests, and nothing done: the file is this window's (backup_owned), no other open window
 * or tab relies on it (backup_claimed_elsewhere()) and, since issue 1980, nothing has replaced
 * it since this session wrote it (backup_is_as_noted(): another session's edits are in a file
 * that is no longer that). Returns 1 with the path in `bak`, 0 with `bak` empty. For a close
 * that saves first and removes afterwards (`xschem backup droppable`): a sheet answered No is
 * left on the way up to a sheet answered Yes, and its "~" must stay until that save has
 * happened. */
int backup_drop_would_unlink(char *bak, int size)
{
  const char *name = xctx->sch[xctx->currsch];
  bak[0] = '\0';
  if(!name || !name[0]) return 0;
  if(!backup_file_name(bak, size, name) || strcmp(bak, xctx->backup_owned) ||
     backup_claimed_elsewhere(bak) || !backup_is_as_noted(bak)) {
    bak[0] = '\0';
    return 0;
  }
  return 1;
}

/* Issues 1978 and 1980: WHAT A FILE IS, AS A WORD TO COMPARE LATER (`xschem backup stamp`):
 * device, inode, size and time, the four things backup_is_as_noted() compares. Empty when
 * there is no file. The close that removes afterwards (hierarchy_carry_saves, xschem.tcl)
 * takes it with the path `droppable` names; by the time it removes, the window has gone up
 * and its one note (backup_owned_st) is about another file, so the removal compares this
 * word (hierarchy_drop_later): a file another session wrote meanwhile is left. */
void backup_file_stamp(const char *bak, char *stamp, int size)
{
  struct stat sb;
  stamp[0] = '\0';
  if(!bak || !bak[0] || stat(bak, &sb)) return;
  my_snprintf(stamp, size, "%lu %lu %ld %ld %ld", (unsigned long)sb.st_dev,
              (unsigned long)sb.st_ino, (long)sb.st_size, (long)sb.st_mtime, backup_stat_nsec(&sb));
}

/* Drop whatever "~" this session still owns, wherever it is. For clear_schematic():
 * the WHOLE buffer (and the hierarchy above it) is being thrown away, so the file
 * to remove is the one we wrote -- which is not necessarily the one beside the name
 * currently in xctx->sch[currsch], e.g. after editing untitled and then opening a
 * cell, or after reloading the same cell. Issue 1486. */
void drop_owned_backup(void)
{
  if(!xctx->backup_owned[0]) return;
  /* issue 1980: not a file that something else has replaced since this session wrote it
   * (backup_is_as_noted()): another session's edits are in it. The claim is given up. */
  /* ISSUE 2100: NOR A FILE THAT ANOTHER OPEN WINDOW OR TAB STILL RELIES ON
   * (backup_claimed_elsewhere()), as every other removal that goes by ownership
   * (remove_backup_file_if_owned(), ask_drop_unsaved()). A sheet cleared in a second tab on
   * the bench (File > Clear Schematic, `xschem clear`, `xschem clear force`) removed the
   * autosave file while the first tab was down in a block with its edits in that file: its
   * way up then showed the bench as saved, the edits gone, with nothing said. The file
   * stays for that tab, this window gives up its claim, and with no other tab on the sheet
   * the file goes with the clear, as before. */
  /* ...AND ONLY WHILE THE SHEET THAT IS THROWN AWAY IS OF THAT TAB'S OWN LINE OF EDITS
   * (xctx->backup_line_of: this window took it from that file). A tab that opened the cell
   * again from its own file, edited and is cleared has written ITS sheet into the file: kept,
   * the file held the sheet just thrown away and the first tab came up to it. Such a file
   * goes with the clear, as it does at that tab's close. */
  if(!(backup_claimed_elsewhere(xctx->backup_owned) && xctx->backup_line_of[0] &&
       backup_same_file(xctx->backup_owned, xctx->backup_line_of)) &&
     backup_is_as_noted(xctx->backup_owned)) {
    xunlink(xctx->backup_owned);
    level_backup_removed_here(xctx->backup_owned); /* issue 1999 */
    backup_part_sweep(xctx->backup_owned); /* issue 1958 */
  }
  xctx->backup_owned[0] = '\0';
  xctx->backup_line_of[0] = '\0';
}

/* Issue 2029: A CLEAR THAT ASKED NOTHING ABOUT THE SHEETS ABOVE LEAVES THEIR AUTOSAVE FILES.
 * xctx->backup_owned is ONE slot, the file this window wrote last: inside a block that has no
 * edit of its own it is the autosave file of a sheet ABOVE, and drop_owned_backup() removed it
 * at `xschem clear force` and at a script's `xschem clear schematic`: the bench's unsaved edits
 * were then in no window and in no file. Called by clear_schematic() (actions.c) before that
 * removal when no answer about the sheets above is held: when the file is the autosave file of
 * a sheet above the one on screen, the claim is given up and the file stays beside its cell,
 * where the next open of the sheet offers it. The file of the sheet on screen is not touched
 * here: it goes with the clear, as before. */
void backup_keep_above(void)
{
  int i;
  char bak[PATH_MAX];
  if(!xctx->backup_owned[0]) return;
  for(i = 0; i < xctx->currsch; ++i) {
    if(!xctx->sch[i] || !xctx->sch[i][0]) continue;
    if(!backup_file_name(bak, S(bak), xctx->sch[i])) continue;
    if(!strcmp(bak, xctx->backup_owned)) {
      xctx->backup_owned[0] = '\0';
      return;
    }
  }
}

/* Issue 1715: does the CURRENT level hold unsaved edits that this session wrote to its own
 * cellName~ backup? Asked by descend_schematic() / descend_symbol() for the level being left, and
 * recorded in xctx->sch_backup_mine[] so go_back() can tell the backup that step B3 of
 * doc/claude/specs/descend_hierarchy_in_memory.md exists for (this session's edits, persisted
 * across a descend) from a "~" some other session left beside the cell. xctx->backup_owned is ONE slot and the child's first edit overwrites it, which is why the
 * answer is recorded per level at descend time and not asked again on the way up. Requires the
 * flag and the owned path being exactly this cell's backup path. autosave_backup is not consulted:
 * with it off nothing is written, so the path is ours only if an earlier write of this session made
 * it, and that file then holds this session's own edits up to that write. Since issue 1951
 * go_back() adopts it whatever autosave_backup says at the ascent (load_backup_mine()), and the
 * user's own way down first makes sure the file holds the sheet as it is (descend_carry_check(),
 * below: written afresh with the autosave on, refused when no file of this window holds it). */
int level_backup_is_mine(void)
{
  char bak[PATH_MAX];
  const char *name = xctx->sch[xctx->currsch];
  if(!xctx->modified) return 0;
  if(!name || !name[0]) return 0;
  if(!backup_file_name(bak, S(bak), name)) return 0;
  return !strcmp(bak, xctx->backup_owned);
}

/* issue 2096: the autosave file `bak` is about to be taken as this window's sheet, and it is
 * not a level of this window's own. 1 when another tab or window of this xschem that holds the
 * sheet with its unsaved edits (it shows it, marked, or left it in the file at its way down) was
 * told that the cell was saved elsewhere since it read it: the sheet in the file is that older
 * sheet. A file no tab of this session holds (an earlier session's) answers 0. Reads only. */
static int backup_holder_saved_elsewhere(const char *bak)
{
  Xschem_ctx **ctxs = get_save_xctx();
  Xschem_ctx *c;
  char other[PATH_MAX];
  int w, i;

  for(w = 0; w < MAX_NEW_WINDOWS; ++w) {
    c = ctxs[w];
    if(!c || c == xctx) continue;
    for(i = 0; i <= c->currsch && i < CADMAXHIER; ++i) {
      if(!c->sch_saved_elsewhere[i] || !c->sch[i]) continue;
      if(i < c->currsch ? !c->sch_backup_mine[i] : !c->modified) continue;
      if(backup_file_name(other, S(other), c->sch[i]) && backup_same_file(bak, other)) return 1;
    }
  }
  return 0;
}

/* Load cellfile's "~" backup as the current buffer's CONTENT while keeping the
 * buffer's logical identity = cellfile (name, title, dir, mtime), flagged modified.
 * Reuses the full load_schematic() (symbol linking, prep flags, viewport) and then
 * re-asserts identity -- the editor "buffer name vs backing file" distinction. Used
 * both by go_back (return to a parent with unsaved edits) and by crash recovery on
 * open. Returns 1 if a backup existed and was loaded, 0 otherwise (the caller should
 * then load cellfile normally). doc/claude/specs/descend_hierarchy_in_memory.md (B3/B8) */
static int load_backup_as_1(const char *cellfile, int set_title, int mine)
{
  char bak[PATH_MAX];
  struct stat sb;
  int on;
  int shared; /* issue 2040 */
  int since;  /* issue 2040: another tab of the same line of edits has written the file since */
  int told;   /* issue 2096: another tab has saved the cell since the sheet in the file was read */
  if(!cellfile || !cellfile[0]) return 0;
  on = tclgetboolvar("autosave_backup");
  if(!mine && !on) return 0;
  if(!backup_file_name(bak, S(bak), cellfile)) return 0;
  if(stat(bak, &sb)) return 0; /* no backup present */
  since = mine && xctx->sch_backup_tab[xctx->currsch] == 3 && xctx->sch_backup_copy[xctx->currsch] &&
          !level_backup_same_bytes(xctx, xctx->currsch, bak, &sb);
  /* issue 2096: the sheet in the file is as old as it was when it was left there: a level of
   * this window keeps what it was told (a file another tab of the same line wrote since has
   * handed its own over: backup_note_identity()); a file another tab holds is that tab's sheet */
  told = mine ? xctx->sch_saved_elsewhere[xctx->currsch] : backup_holder_saved_elsewhere(bak);
  xctx->sch_saved_elsewhere[xctx->currsch] = 0; /* issue 2453: no read of the cell's file, no place in the undo list */
  annot_show_backup_load(1);  /* issue 1953: the sheet's own autosave file is the sheet (actions.c) */
  load_schematic(1, bak, set_title, 1);             /* content from the ~ file   */
  annot_show_backup_load(0);
  xctx->sch_saved_elsewhere[xctx->currsch] = told; /* issue 2096: the cell's file was not read */
  /* issue 2040: is this sheet another tab's line of edits? The way up of a level that was
   * (sch_backup_tab[]: 3), or a sheet taken from a file another tab of this xschem relies on;
   * and the tabs that went down from this very sheet share the line from now on */
  shared = mine ? (xctx->sch_backup_tab[xctx->currsch] == 3) : backup_claimed_elsewhere(bak);
  level_backup_taken(bak);
  /* ISSUE 1957: THE MODE IS THE SHEET'S, NOT THE AUTOSAVE FILE'S. load_schematic() takes the
   * read-only mode from the file it read, and that file is the autosave file: with that file made
   * read-only (or its file system turned read-only) the sheet came back read-only, a read-only
   * sheet is never flagged, and its edits stood on screen with no `*`, held by nothing: the next
   * way down left them only in the file and nothing was said. Only that case is changed (a load
   * that came back read-only from an autosave file that cannot be written): a level this window
   * left with unsaved edits (mine: go_back() asked sch_backup_mine[]) was editable when it was
   * left and is editable again (go_back() gives a level left read-only its mode back afterwards,
   * sch_readonly[]); for a file nobody vouches for the mode follows the cell's own file. Every
   * other load through here is as it was. */
  if(xctx->readonly && !file_writable(bak)) {
    xctx->readonly = mine ? 0 : (!stat(cellfile, &sb) ? !file_writable(cellfile) : 0);
  }
  /* ...and the file is this window's before the flag is set: set_modify() below writes it, and
   * a write that cannot be made must be told apart from another session's file by the next way
   * down (descend_carry_check(): autosave-write-failed, not foreign-autosave-file). */
  if(mine) {
    my_strncpy(xctx->backup_owned, bak, S(xctx->backup_owned));
    backup_note_identity(bak); /* issue 1980: the file as it was taken over */
  }
  /* restore the logical identity: this buffer IS cellfile, not cellfile~ */
  my_strdup2(_ALLOC_ID_, &xctx->sch[xctx->currsch], cellfile);
  my_strncpy(xctx->current_name, rel_sym_path(cellfile), S(xctx->current_name));
  my_strncpy(xctx->current_dirname, tcl_call("get_directory", cellfile, NULL, NULL),
             S(xctx->current_dirname));
  if(!stat(cellfile, &sb)) xctx->time_last_modify = sb.st_mtime;
  /* issue 2040: the way up of a level this window left with an edit of its own keeps the cell
   * file's time as the window knew it at the way down (level_backup_note()), as
   * level_backup_return() does: taking the time of this moment made the next File > Save
   * write over a cell that another tab or another xschem had saved meanwhile, with nothing
   * asked (after a way up that showed the window's own bench, one more way down and up lost
   * the question the sentence promises). A level that shares its line of edits with another
   * tab (3) takes the time of the moment, as before: that tab's save is this line's own. */
  if(mine && xctx->sch_backup_tab[xctx->currsch] != 3) {
    xctx->time_last_modify = xctx->sch_backup_cell_time[xctx->currsch];
  }
  set_modify(1);                                     /* unsaved vs cellfile        */
  /* issue 1992: a sheet that was taken from a file which another window or tab of this session
   * holds, and that could not make the file its own (the write above failed): the tab a door
   * opens beside the sheet (newwin_restore_unsaved, xschem.tcl). Until its first edit of its
   * own (write_backup() takes the mark off) it holds no edits but the other window's; the way
   * down asks (descend_carry_check()). */
  xctx->backup_carried = (!mine && strcmp(bak, xctx->backup_owned) && backup_claimed_elsewhere(bak)) ? 1 : 0;
  /* issue 2077: ...and, whether that write worked or not, a sheet taken from a file that
   * another window or tab of this session holds is nothing of this window's own while no
   * edit is made here: noted with the count of edits as it stands now (level_from_tab()) */
  xctx->backup_from_tab = (!mine && backup_claimed_elsewhere(bak)) ? 1 : 0;
  xctx->backup_from_tab_seq = xctx->modify_seq;
  if(mine && !on) {
    /* issue 1951: with the autosave off set_modify() wrote nothing and noted the sheet as ahead
     * of its file. It is not: the sheet IS that file, read a moment ago, and the file is this
     * window's (go_back() asked sch_backup_mine[]). Say so, so that the next way down from this
     * sheet is not refused for an edit the file holds, and the discard paths know the file. */
    my_strncpy(xctx->backup_owned, bak, S(xctx->backup_owned));
    backup_note_identity(bak); /* issue 1980 */
    xctx->backup_ahead = 0;
  }
  xctx->backup_shared = shared; /* issue 2040: after set_modify()'s write, which is no edit */
  if(since) {
    /* issue 2040: ONE SENTENCE WHEN THE SHEET COMES BACK WITH ANOTHER TAB'S EDITS. In one line of
     * edits (sch_backup_tab[]: 3) the way up reads the file whichever tab wrote it, as before.
     * When its bytes are not the ones this tab left, another tab has edited the sheet since,
     * and whether those edits were kept or thrown away there, they are on this sheet now. It
     * was shown as this tab's own with nothing said. */
    char cell[PATH_MAX];
    char msg[PATH_MAX + 200];
    char brief[PATH_MAX + 100];
    my_strncpy(cell, get_cell_w_ext(cellfile, 0), S(cell));
    my_snprintf(msg, S(msg), "Going up: '%s' comes back with the edits that another tab or window of this "
      "xschem has made to it since this tab went down.", cell);
    my_snprintf(brief, S(brief), "See the Command window: '%s' comes back with another tab's edits.", cell);
    statusmsg_hold(brief, 1);
    tclsetvar("way_up_shared_msg", msg);
    if(has_x) tcleval("if {[info procs ciw_echo] ne {}} {ciw_echo $::way_up_shared_msg note}");
  }
  return 1;
}

int load_backup_as(const char *cellfile, int set_title)
{
  int r;
  backup_being_taken = 1; /* issue 2099: see autosave_file_is_another_tabs() */
  r = load_backup_as_1(cellfile, set_title, 0);
  backup_being_taken = 0;
  if(r) backup_line_note(cellfile); /* issue 2100 */
  return r;
}

/* ISSUE 1951 (shape 1): THE WAY UP READS THE FILE THIS WINDOW WROTE, WHATEVER THE SETTING SAYS AT
 * THAT MOMENT. For go_back() alone, and only for a level the descend noted as carried in a file
 * of this window (xctx->sch_backup_mine[]). load_backup_as() declines while autosave_backup is
 * off, which is right for a file nobody vouches for (crash recovery on open, `xschem
 * load_backup`) and was wrong here: an edit made with the autosave on, a way down, the setting
 * switched off inside the block, the way up: the sheet came back as saved, without its `*`, and
 * the edit was left only in the file. Nothing is written by this with the autosave off. */
int load_backup_mine(const char *cellfile, int set_title)
{
  int r = load_backup_as_1(cellfile, set_title, 1);
  if(r) backup_line_note(cellfile); /* issue 2100 */
  return r;
}

/* issue 2102: 1 when the window that shows the current sheet shows tabs: the main window with
 * its tab strip (`.tabs`, setup_tabbed_interface in xschem.tcl). 0 for a window of its own
 * (xctx->top_path is not empty: it has no strip) and with no display. Reads only. */
static int window_shows_tabs(void)
{
  int r;
  Tcl_Obj *saved;
  if(!has_x || !xctx || (xctx->top_path && xctx->top_path[0])) return 0;
  saved = Tcl_GetObjResult(interp);
  Tcl_IncrRefCount(saved);
  tcleval("expr {[info commands winfo] ne {} && [winfo exists .tabs]}");
  r = !strcmp(tclresult(), "1");
  Tcl_SetObjResult(interp, saved);
  Tcl_DecrRefCount(saved);
  return r;
}

/* ISSUE 1999: THE WAY BACK UP TO A LEVEL WHOSE AUTOSAVE FILE IS NOT THERE TO BE TAKEN
 * (level_backup_replaced() answered `why`: 1 another xschem has written it, 2 it is gone and
 * this process did not remove it, 3 it cannot be read). The file, where there is one, is left
 * exactly as it is. With why 1 the claim on its path is given up, so that no discard of this
 * window removes it and neither a way down nor a walk from here writes over it unasked
 * (descend_carry_check() and quiet_walk_refusal refuse: "foreign-autosave-file"). What the
 * window shows is its OWN sheet, as it left it, from the bytes kept at the way down: they go
 * into a file of the session's temporary folder (open_tmpfile(); nothing is made beside the
 * cell), load_schematic() reads the sheet's content from there under the cell's own name and
 * folder (load_content_from), and the file is removed at once. The sheet comes back flagged,
 * and NOTHING is written: xctx->backup_ahead says the sheet is in no file. The cell file's
 * time is the one this window knew, so a save here asks first when another session has saved
 * the cell meanwhile.
 * When the bytes cannot be read back (the temporary folder takes no file) the cell is read as
 * saved, the bytes STAY held for this sheet (`xschem backup held <file>` writes them out;
 * until the next way down from it or the tab's close), and the sentence says so. When no
 * bytes were kept (why 1 only: a level left with the autosave off whose file was already
 * another session's), the cell is read as saved and the sentence says the edits are gone.
 * Says one sentence either way: whole to the Command window and ::way_up_file_msg, a short form
 * on the status line (::way_up_file_brief); ::way_up_file is `kept` or `lost` (the close's
 * walk stops at `lost`: way_up_file_lost_stop, xschem.tcl). No box, for a hand and for a
 * script alike. Returns 1 when this window's sheet is shown. */
int level_backup_return(const char *cellfile, int set_title, int why)
{
  char bak[PATH_MAX];
  char tmp[PATH_MAX];
  char cell[PATH_MAX];
  char bakcell[PATH_MAX];
  char msg[3 * PATH_MAX + 1600];
  char brief[PATH_MAX + 300];
  const char *what;   /* what was found, for the whole sentence */
  const char *swhat;  /* ...and for the status line */
  char *tmpname = NULL;
  FILE *fd;
  int level = xctx->currsch;
  int ok = 0;
  int held = (level >= 0 && level < CADMAXHIER && xctx->sch_backup_copy[level] != NULL);
  int tab = 0;        /* issue 2040: another tab or window of THIS xschem wrote the file (1), removed it (2) */
  const char *who;    /* ...and then the words are a tab's */
  const char *Who;
  /* issue 2096: what this level was told of another tab's save of the cell; the bytes shown
   * below are the sheet as it was left, so it holds for them */
  int told = (level >= 0 && level < CADMAXHIER) ? xctx->sch_saved_elsewhere[level] : 0;
  const char *bwho;   /* issue 2102: the word of the short forms */

  if(!cellfile || !backup_file_name(bak, S(bak), cellfile)) bak[0] = '\0';
  if(bak[0] && level >= 0 && level < CADMAXHIER) {
    if(why == 1 && xctx->sch_backup_tab[level] == 1 && level_backup_as_noted(xctx, level, bak)) tab = 1;
    if(why == 2 && xctx->sch_backup_tab[level] == 2) tab = 2;
  }
  who = tab ? "tab" : "window";
  Who = tab ? "This tab" : "This window";
  /* ISSUE 2102: THE SHORT FORMS SAY `tab` WHEREVER THE SCHEMATIC WINDOW SHOWS TABS. They said
   * `this window's` in a tab of the window with the tab strip, where the window holds several
   * sheets and the sentence is about one of them. Only the word, in the short forms (the
   * status line, ::way_up_file_brief) and, since issue 2198, in the whole sentence (below); a
   * window of its own (no strip) and a session with no display keep `this window's`. */
  bwho = (tab || window_shows_tabs()) ? "tab" : "window";
  /* ISSUE 2198: THE WHOLE SENTENCE SAYS `tab` WHERE THE SHORT FORM DOES. In a tab of the window
   * with the tab strip the Command window still read `This window shows ...`, `the file this
   * window wrote` and `gives up this window's edits` under a short form that said `this tab's`.
   * Only the word: what is shown, kept and written is as it was. */
  who = bwho;
  Who = !strcmp(bwho, "tab") ? "This tab" : "This window";
  if(why == 1 && bak[0] && !strcmp(bak, xctx->backup_owned)) xctx->backup_owned[0] = '\0';
  tmp[0] = '\0';
  if(level >= 0 && level < CADMAXHIER && xctx->sch_backup_copy[level] &&
     (fd = open_tmpfile("xschem_level_", ".sch", &tmpname))) {
    size_t n = xctx->sch_backup_copy_len[level];
    my_strncpy(tmp, tmpname, S(tmp));
    ok = (fwrite(xctx->sch_backup_copy[level], 1, n, fd) == n);
    if(ferror(fd)) ok = 0;
    if(fflush(fd)) ok = 0;
    if(fclose(fd)) ok = 0;
    if(ok) {
      annot_show_backup_load(1);
      load_content_from = tmp;
      ok = load_schematic(1, cellfile, set_title, 0);
      load_content_from = NULL;
      annot_show_backup_load(0);
    }
    xunlink(tmp);
  }
  if(ok) {
    int save_no_autosave = xctx->no_autosave;
    xctx->time_last_modify = xctx->sch_backup_cell_time[level];
    xctx->readonly = 0;   /* it held unsaved edits when it was left; go_back() gives a mode back */
    xctx->no_autosave = 1; /* flagged, and nothing written at this moment */
    set_modify(1);
    xctx->no_autosave = save_no_autosave;
    xctx->backup_ahead = 1;
    xctx->sch_saved_elsewhere[level] = told; /* issue 2096: the cell's file was not read */
    level_backup_forget(xctx, level); /* shown: consumed */
  } else {
    load_schematic(1, cellfile, set_title, 1);
    if(level >= 0 && level < CADMAXHIER) xctx->sch_backup_known[level] = 0; /* the bytes stay */
    if(held) my_strdup2(_ALLOC_ID_, &xctx->sch_backup_held_for[level], cellfile); /* ...and whose they are */
  }
  my_strncpy(cell, get_cell_w_ext(cellfile, 0), S(cell));
  my_strncpy(bakcell, bak[0] ? get_cell_w_ext(bak, 0) : "", S(bakcell));
  if(why == 2) {
    what = tab ? "is gone: another tab or window of this xschem has removed it, by a save there or when "
                 "its own edits were thrown away"
               : "is gone, and this xschem did not remove it: most likely another xschem session that has "
                 "this cell open has saved it or closed it";
    swhat = "is gone";
  } else if(why == 3) {
    what = "could not be read";
    swhat = "cannot be read";
  } else {
    what = tab ? "is no longer the file this tab wrote when it went down: another tab or window of this "
                 "xschem has written it since, and that tab's sheet is in it. That file was left as it is"
               : !strcmp(bwho, "tab") /* issue 2198: the word only */
               ? "is no longer the file this tab wrote when it went down: something else has written it "
                 "since, most likely another xschem session that is editing this cell, and then that session's "
                 "unsaved edits are in it. That file was left as it is"
               : "is no longer the file this window wrote when it went down: something else has written it "
                 "since, most likely another xschem session that is editing this cell, and then that session's "
                 "unsaved edits are in it. That file was left as it is";
    swhat = tab ? "is another tab's" : !strcmp(bwho, "tab") ? "is not this tab's" : "is not this window's";
  }
  /* ISSUE 2042: THE POINTER TO THE COMMAND WINDOW COMES FIRST IN THE SHORT FORMS. It stood last,
   * and in a window narrower than the short form the status line cut exactly that: the one
   * part that says where the whole sentence is. A cut now takes the end of the reason. */
  if(ok) {
    my_snprintf(brief, S(brief), "See the Command window: '%s' shows this %s's own edits; its autosave "
      "file %s.", cell, bwho, swhat);
    if(why == 1 && tab) {
      /* issue 2040: the words of the way down's refusal beside another tab's file (carry_check()) */
      my_snprintf(msg, S(msg), "Going up: the autosave file of '%s' (%s) %s. This tab shows '%s' with its "
        "own unsaved edits, as it left them; they are in no file now. Two tabs on one sheet do not keep "
        "their unsaved edits apart, and only one of them can keep the sheet: either save in the other tab "
        "and take its sheet here (File > Reload, which gives up this tab's edits), or close the other tab "
        "without saving and then File > Save here. While the other tab is open, a save here removes that "
        "autosave file and an edit here is written over it.", cell, bakcell, what, cell);
    } else if(why == 1) {
      my_snprintf(msg, S(msg), "Going up: the autosave file of '%s' (%s) %s. %s shows '%s' with its "
        "own unsaved edits, as it left them; they are in no file now. Only one of the two sessions can keep "
        "the cell: no order of saving keeps both sessions' edits in the file. Either save in the other "
        "session and take its sheet here (File > Reload, which gives up this %s's edits), or close the "
        "other session without saving and then File > Save here. While the other session is open, a save "
        "here removes its autosave file and an edit here is written over it.", cell, bakcell, what, Who, cell, who);
    } else {
      my_snprintf(msg, S(msg), "Going up: the autosave file of '%s' (%s) %s. %s shows '%s' with its "
        "own unsaved edits, as it left them, from the copy it kept; they are in no file now. File > Save "
        "writes them into the cell (it asks first when the cell on the disk has changed since this %s "
        "read it); File > Reload gives them up and shows the cell as it is on the disk.",
        cell, bakcell, what, Who, cell, who);
    }
  } else if(held) {
    my_snprintf(brief, S(brief), "See the Command window: '%s' is shown as saved; this %s's unsaved "
      "edits of it are not on the sheet.", cell, bwho);
    my_snprintf(msg, S(msg), "Going up: the autosave file of '%s' (%s) %s. This %s's unsaved edits of "
      "'%s' are in a copy it kept, and that copy could not be read back through the temporary folder "
      "(%s): the sheet is shown as saved, without them. This %s still holds them until it goes down "
      "from this sheet again or is closed: type  xschem backup held <file>  in the Command window to "
      "write them into a new file of that name, which File > Open then shows.",
      cell, bakcell, what, who, cell, tclgetvar("XSCHEM_TMP_DIR") ? tclgetvar("XSCHEM_TMP_DIR") : "", who);
  } else {
    my_snprintf(brief, S(brief), "See the Command window: '%s' is shown as saved; this %s's unsaved "
      "edits of it are gone.", cell, bwho);
    my_snprintf(msg, S(msg), "Going up: the autosave file of '%s' (%s) %s. This %s's unsaved edits of "
      "'%s' were in the file it wrote, and it kept no copy of them: the sheet is shown as saved, without "
      "them, and they have to be made again. %s", cell, bakcell, what, who, cell,
      tab ? "Two tabs on one sheet do not keep their unsaved edits apart: either save in the other tab and "
            "File > Reload here before editing, or close the other tab first."
          : "Only one of the two sessions can keep the cell: either save "
            "in the other session and File > Reload here before editing, or close the other session first.");
  }
  statusmsg_hold(brief, 1);
  tclsetvar("way_up_file", ok ? "kept" : "lost");
  tclsetvar("way_up_file_msg", msg);
  tclsetvar("way_up_file_brief", brief);
  if(has_x) tcleval("if {[info procs ciw_echo] ne {}} {ciw_echo $::way_up_file_msg error}");
  return ok;
}

/* ISSUE 2097 -- THE WAY DOWN OF A TAB THAT ONLY CARRIED THE SHEET DOES NOT MAKE ITS AUTOSAVE FILE
 * ANEW. A tab that a door opened on a block and that went up to the bench shows the bench with
 * the other tab's unsaved edits, taken from the autosave file of that tab's line of edits, and
 * reads `*` for it. When the other tab then SAVED the bench (its save removes the autosave
 * file) and this tab went down again, the way down wrote the file anew with the older sheet
 * this tab still showed: the tab's close then asked about the bench, and its Yes wrote the
 * older sheet over what the other tab had saved (the save asks first since issue 2096).
 * 1 when the sheet on screen is such a sheet: it came up from the file of a line of edits
 * this window shares with another tab (xctx->backup_from_tab is 2, xctx->backup_shared), no
 * edit was made here since (the count of edits), the autosave is on, the file's name is the
 * one this window took the sheet from, and NOTHING stands under that name now. The way down
 * then writes nothing (carry_check()): nothing of that sheet is kept, the level counts as
 * holding no edit (level_holds_edits()), and the way back up reads the cell as it is saved,
 * or the file another tab has written since, and says one sentence (way_up_carried_say()).
 * A file that IS there is written as before, whoever wrote it last: the way down of such a
 * tab still goes over the other tab's newer autosave file (the issue's Limits). Reads only. */

/* issues 2097 and 2098: THE ONE TEST OF "THIS TAB ONLY CARRIED THE SHEET". 1 when the sheet on
 * screen holds nothing of this window's own: it came up from the file of a line of edits this
 * window shares with another tab (xctx->backup_from_tab is 2, xctx->backup_shared), no edit
 * was made here since (the count of edits), and bak, the autosave file's name of the sheet,
 * is the name this window took the sheet from. Asked by the way down that writes nothing
 * (only_carried_and_no_file()) and by the No at a save's question that writes nothing
 * (backup_after_declined_save()), so the two answer alike. Reads only. */
static int sheet_only_carried(const char *bak)
{
  return xctx->backup_from_tab == 2 && xctx->backup_from_tab_seq == xctx->modify_seq &&
         xctx->backup_shared && !strcmp(bak, xctx->backup_owned);
}

static int only_carried_and_no_file(void)
{
  char bak[PATH_MAX];
  struct stat sb;
  const char *name = xctx->sch[xctx->currsch];
  if(!xctx->modified || !name || !name[0] || !tclgetboolvar("autosave_backup")) return 0;
  if(!backup_file_name(bak, S(bak), name) || !sheet_only_carried(bak)) return 0;
  return stat(bak, &sb) != 0;
}

/* issue 2097: the one sentence of the way back up to such a level (go_back(), actions.c).
 * took: the level's file was read (another tab or window has written it since); else the cell
 * was read as it is saved. Whole to the Command window and ::way_up_carried_msg, a short form
 * on the status line. */
void way_up_carried_say(const char *cellfile, int took)
{
  char cell[PATH_MAX];
  char msg[PATH_MAX + 500];
  char brief[PATH_MAX + 200];
  my_strncpy(cell, get_cell_w_ext(cellfile, 0), S(cell));
  if(took) {
    my_snprintf(msg, S(msg), "Going up: '%s' comes back with the edits that another tab or window of "
      "this xschem has made to it: this tab only carried the unsaved sheet it showed before, made no "
      "edit of its own to it and kept none of it.", cell);
    my_snprintf(brief, S(brief), "See the Command window: '%s' comes back with another tab's edits.", cell);
  } else {
    my_snprintf(msg, S(msg), "Going up: '%s' is shown as it is saved: this tab only carried the unsaved "
      "sheet it showed before, made no edit of its own to it, and kept none of it once the autosave "
      "file of that sheet was gone (a save of the cell in another tab or window removes it).", cell);
    my_snprintf(brief, S(brief), "See the Command window: '%s' is shown as saved; this tab only "
      "carried the sheet it showed before.", cell);
  }
  statusmsg_hold(brief, 1);
  tclsetvar("way_up_carried_msg", msg);
  if(has_x) tcleval("if {[info procs ciw_echo] ne {}} {ciw_echo $::way_up_carried_msg note}");
}

/* ISSUES 1951 AND 1952: MAY THE USER'S OWN WAY DOWN LEAVE THIS SHEET? Going down throws the sheet
 * away and the way up reads it again; the one thing that brings unsaved edits back is the sheet's
 * autosave file. So before descend_schematic() (the titled forms: Ctrl-x, `e`, the menu and
 * toolbar entries, `xschem descend` typed, the navigation procs that use that form) and
 * descend_symbol() leave a sheet flagged modified, the file has to hold the sheet as it is:
 *
 *   autosave on,  no file or this window's file : the file is written afresh, now, and the write is
 *                                                 checked (write_backup() answers 1). Cures the
 *                                                 edit made while the autosave was off (shape 2).
 *                                                 A write that fails: REFUSED, "autosave-write-failed"
 *                                                 (issue 1952; the write after an edit still says
 *                                                 nothing, the way down is where it is caught).
 *   autosave on,  a file this window did not    : REFUSED, "foreign-autosave-file". Writing would
 *                 write is beside the cell        replace another session's (or another window's)
 *                                                 unsaved work; going down would lose this sheet's.
 *   autosave off, this window's file holds the  : goes down; nothing is written (the edit was made
 *                 sheet (not ahead of it)         with the autosave on; go_back() reads that file).
 *   autosave off, otherwise                     : REFUSED, "unsaved-not-carried" (issue 1951, shape
 *                                                 3; issue 0626). `off` keeps its meaning: nothing
 *                                                 is written beside the cell.
 *
 * A refusal moves nothing: the sheet, its flag, its undo list and the files beside the cell are as
 * they were (since issue 1958 a write that failed leaves the autosave file of the last good write;
 * only a write made in place, write_backup(), can still cut it; the sheet is whole). The write
 * leaves out what is in hand (issue 1956, write_backup_leaving()). The whole
 * sentence goes to the Command window (ciw_echo) and to ::descend_refused_msg; the status line
 * (descend_set_error()) gets a short form with the way out first, also in ::descend_refused_brief. No box is put up: a script, a test or a walk can never block
 * here, and `xschem get descend_error` carries the token.
 * NOT asked by the forms without a title (`xschem descend <n> 2`, `descend 1 6`: the quiet walks,
 * which have quiet_walk_refusal, src/xschem.tcl) nor by a form that sets bit 8 of set_title
 * (ase::hier_redescend, the way home of ASE-L's own trip, which has ase::with_design_current's
 * gate): those behave as before. Returns 1 when the sheet may be left. */
/* issue 1999: walk = 1 asks for a walk of the product (quiet_walk_refusal, xschem.tcl: `xschem
 * backup foreign`): only the case of a file that is not this window's and that no other
 * window or tab of this session holds is looked at (another session's file), nothing
 * is written, and the sentence is left in ::walk_refused_msg for the walk's door to say (not
 * said here, no status line, no token). */
static int carry_check(const char *verb, int walk)
{
  char bak[PATH_MAX];
  char msg[3 * PATH_MAX + 1200];
  char brief[512];
  char cell[PATH_MAX];
  char bakcell[PATH_MAX];
  char dir[PATH_MAX];
  struct stat sb;
  const char *name = xctx->sch[xctx->currsch];
  const char *code;
  const char *save_way;   /* the way out through a save, as it works for THIS sheet (whole) */
  const char *save_brief; /* ...and for the status line */
  char *slash;
  int on, have, exists, mine, nosave;
  int held = 0, door = 0; /* issue 1992 */
  int also = 0;           /* issues 2076, 2040: this window's file, and another tab holds the sheet too (below) */

  if(!xctx->modified) return 1; /* nothing to carry */
  if(!name || !name[0]) return 1;
  on = tclgetboolvar("autosave_backup");
  have = backup_file_name(bak, S(bak), name);
  exists = have && !stat(bak, &sb);
  mine = have && !strcmp(bak, xctx->backup_owned);
  /* issues 1992 and 1999: who else holds a file that is there and is not this window's is
   * asked before the walk's line (the three cases are told apart inside `if(on)`, below). A
   * walk is refused only beside ANOTHER SESSION's file: a file that another tab or window of
   * this session holds (held; door implies it) is no reason for a walk to refuse, and
   * nothing is written for a walk here. The walk's own `xschem backup write` comes after
   * this answer and does what it always did (rows J of
   * tests/headless/test_autosave_sentence_names_the_cause_1992.tcl). */
  held = exists && !mine && backup_claimed_elsewhere(bak);
  door = held && xctx->backup_carried && !file_writable(bak);
  /* ISSUES 2076 AND 2040: A TAB THAT TOOK THE FILE OVER AT ITS WAY UP IS NOT ALONE ON THE
   * SHEET. The tab a door made beside the bench, gone up (Edit > Pop), names the autosave
   * file as its own (load_backup_as_1(): mine), while the tab the door was pressed in still
   * shows the bench with its edits. When that file can then not be written and this tab
   * holds an edit of its own, the refusal named the file and `File > Save first`, and that
   * save removes the autosave file the other tab relies on. Two tests are asked, and only
   * where both say yes are the words about the other tab said (below): another tab or
   * window relies on the file (backup_claimed_elsewhere(), issue 2040: the file,
   * not its spelling) AND holds the sheet with unsaved edits of its own
   * (sheet_edits_held_elsewhere(): a tab that only took the sheet from a door does not
   * count, and File > Save first stays right beside it). */
  also = exists && mine && backup_claimed_elsewhere(bak) && sheet_edits_held_elsewhere(name);
  if(walk == 1 && !(on && exists && !mine && !held)) return 1;
  /* issue 2040: walk = 2 asks for a DOOR into a new tab or window (newwin_foreign_refusal,
   * xschem.tcl), which writes this sheet's autosave file as a walk does. Refused beside
   * another session's file, as a walk, and also beside a file that another tab or window of
   * this xschem holds when the door's write WOULD go over it (the file can be written): the
   * state after a way up that showed this tab's own bench, where the way down by the key is
   * refused. A file that cannot be written is left to the door's own write, as before. */
  if(walk == 2 && !(on && exists && !mine && (!held || file_writable(bak)))) return 1;
  /* issue 2075: walk = 3 asks for a door into a new tab or window BEFORE its box `Already
   * open` (door_unwritable_check(), newwin_refused_first in xschem.tcl). The tab such a door
   * makes takes this sheet's edits from the autosave file and is refused at its own way down
   * when that file cannot be written; the box was asked first, for a tab that could not open.
   * Only that case is looked at: the autosave on, and a plain file under the autosave file's
   * name that cannot be written. Nothing is written, and the refusal is the one the way down
   * from this window would say (the words about the file, or about the other tab). Every
   * other case answers 1 and the door goes on as it did. */
  if(walk == 3) {
    int plain = exists && S_ISREG(sb.st_mode);
#ifdef __unix__
    if(plain && name_is_link(bak)) plain = 0;
#endif
    if(!(on && plain && !file_writable(bak))) return 1;
  }
  my_strncpy(cell, get_cell_w_ext(name, 0), S(cell));
  my_strncpy(bakcell, have ? get_cell_w_ext(bak, 0) : "", S(bakcell));
  /* A WAY OUT IS NAMED ONLY WHERE IT WORKS. File > Save
   * answers "file opening for write failed!" when the sheet's file (or, for a sheet never saved,
   * its folder) cannot be written, and "schematic is read-only" on a sheet that is read-only in
   * the editor. So the save that is named is the one that works for this sheet. */
  my_strncpy(dir, name, S(dir));
  slash = strrchr(dir, '/');
  if(slash && slash != dir) *slash = '\0';
  nosave = !stat(name, &sb) ? !file_writable(name) : (slash ? !file_writable(dir) : 0);
  /* issue 2075: ...and only where the sheet's own file can be written. Where it cannot (a
   * read-only library: the cell file, or the whole folder) the tab the door makes shows the
   * sheet read-only, takes no edit and is not refused: the door goes on as it always did. */
  if(walk == 3 && nosave) return 1;
  if(nosave) {
    /* closing pass (the reader's S1): in the user's form File > Save as is a form with Library,
     * Cell and View, not a folder chooser, so the words name what is seen there */
    save_way = "File > Save as, into another library that can be written (or File > Reload, which gives the edits up)";
    save_brief = "File > Save as (another library), or File > Reload";
  } else if(xctx->readonly) {
    save_way = "Edit > Make Editable, then File > Save";
    save_brief = "Edit > Make Editable, then File > Save";
  } else {
    save_way = "File > Save";
    save_brief = "File > Save first";
  }
  if(on) {
    /* ISSUE 1992: A FILE OF THIS SESSION THAT CANNOT BE WRITTEN IS NOT ANOTHER SESSION'S. A tab
     * or window opened beside the sheet (the Descend form's New tab and New window, File > Open
     * selected schematic in new window) takes the sheet's edits from the autosave file and
     * writes it; with that file read-only the write fails, the file is not this window's, and
     * the refusal blamed another xschem session that is not there. Three cases now, for a
     * file that is there and is not this window's:
     *   door  the sheet was taken from that file by such a door and holds no edit of its own
     *         (xctx->backup_carried), the file cannot be written, and the window the door
     *         was pressed in holds it: the write is tried, and its refusal names the file
     *         that cannot be written and File > Save;
     *   held  another window or tab of THIS session holds the file with edits of its own
     *         (backup_claimed_elsewhere()): refused, in words about that tab, never about
     *         another session, and never with File > Save alone, which would take the other
     *         tab's file away;
     *   else  another session's file: refused as before.
     * (held and door are asked above, before the line for a walk.) */
    int tabwords = 0; /* the words about the other tab are said (at the end of this block) */
    if(exists && !mine && !door) {
      code = "foreign-autosave-file";
      if(held) {
        tabwords = 1;
      } else {
      /* closing pass (the reader's S2, measured with two xschem processes): NO ORDER OF SAVING
       * KEEPS BOTH SESSIONS' EDITS IN THE FILE. The other session saves, a save here then asks
       * "Has been changed since opening. Save anyway?" and Yes writes this window's sheet over
       * what the other session saved. So the words give the choice that exists: one session
       * keeps the cell. */
      my_snprintf(brief, S(brief), "Not going down: save the other session and Reload here, or close it and Save here.");
      my_snprintf(msg, S(msg), "%s: not going down. '%s' has unsaved edits, and the autosave file beside it "
        "(%s) is not this session's: another xschem session is editing this cell and has unsaved edits of "
        "its own. Only one of the two sessions can keep the cell: no order of saving keeps both sessions' "
        "edits in the file. Either save in the other session and take its sheet here (File > Reload, which "
        "gives up this %s's edits), or close the other session without saving and then %s here. A "
        "save here while the other session is open removes its autosave file, and its edits are then in no "
        "file. Nothing was changed.", verb, cell, bakcell,
        window_shows_tabs() ? "tab" : "window", /* issue 2198: the word of the way up's sentence */
        save_way);
      }
    } else {
      const char *why;
      /* issue 2075: a door that asks before its box (walk 3) tries no write: the file is there
       * and cannot be written, which is the cause a write would measure */
      if(walk == 3) { /* nothing is written */ }
      /* issue 2097: a sheet this tab only carried, whose autosave file is gone, is not written
       * anew by the way down (only_carried_and_no_file(), above) */
      else if(walk == 0 && only_carried_and_no_file()) return 1;
      else if(write_backup_leaving()) return 1; /* issue 1956: without what is in hand */
      code = "autosave-write-failed";
      /* issue 1992: the cause the write measured (backup_last_write_why()), so that the edit's
       * sentence and this refusal do not give two causes for one failure. A full disk, a link
       * and a folder under the autosave file's name have their own words; the others are as
       * they were */
      why = (walk == 3) ? "file" : backup_last_write_why();
      /* issues 2076, 2040: the file cannot be written and another tab still holds
       * this sheet with edits of its own (also, above): the words about that tab, as the way
       * down says them for a file that is not this window's. A full disk, a link and a folder
       * under the file's name keep their own words: no plain save is the way out there. */
      if(also && strcmp(why, "full") && strcmp(why, "link") && strcmp(why, "dir")) {
        code = "foreign-autosave-file";
        tabwords = 1;
      }
      my_snprintf(brief, S(brief), "Not going down: %s (%s).", save_brief,
                  nosave ? "folder not writable" : "autosave file not writable");
      if(!strcmp(why, "full")) {
        my_snprintf(brief, S(brief), "Not going down: disk full. Free some space, or File > Save as into another library.");
        my_snprintf(msg, S(msg), "%s: not going down. '%s' has unsaved edits and its autosave file cannot be "
          "written (%s): the disk is full, or a quota stops the write. Free some space there, or save the "
          "sheet in a folder that has room (File > Save as, and choose another Library), then go down again. "
          "The way back up would lose the edits. The sheet is as it was.", verb, cell,
          have ? bak : "this sheet's name gives none");
      } else if(!strcmp(why, "link") || !strcmp(why, "dir")) {
        const char *what = !strcmp(why, "link") ? "a symbolic link" : "a folder";
        const char *that = !strcmp(why, "link") ? "that link" : "that folder";
        my_snprintf(brief, S(brief), "Not going down: %s (%s under the autosave file's name).", save_brief, what);
        my_snprintf(msg, S(msg), "%s: not going down. '%s' has unsaved edits and its autosave file cannot be "
          "written: %s stands under its name (%s) and nothing is written through it. %s first, or remove "
          "%s, then go down again. The way back up would lose the edits. The sheet is as it was.", verb, cell,
          what, bak, save_way, that);
      } else if(nosave) {
        my_snprintf(msg, S(msg), "%s: not going down. '%s' has unsaved edits and its autosave file cannot be "
          "written (%s): %s, then go down again. The way back up would lose the edits. The sheet is as it "
          "was.", verb, cell, have ? bak : "this sheet's name gives none", save_way);
      } else {
        my_snprintf(msg, S(msg), "%s: not going down. '%s' has unsaved edits and its autosave file cannot be "
          "written (%s): %s first, or make that file and its folder writable, then go down again. The way "
          "back up would lose the edits. The sheet is as it was.", verb, cell,
          have ? bak : "this sheet's name gives none", save_way);
      }
    }
    if(tabwords) {
      my_snprintf(brief, S(brief), "Not going down: save in the other tab and Reload here, or close it and Save here.");
      my_snprintf(msg, S(msg), "%s: not going down. '%s' has unsaved edits, and the autosave file beside it "
        "(%s) holds the edits of another tab or window of this session on the same sheet. Two tabs on one "
        "sheet do not keep their unsaved edits apart, and only one of them can keep the sheet: either save "
        "in the other tab and take its sheet here (File > Reload, which gives up this tab's edits), or close "
        "the other tab without saving and then %s here. A save here while the other tab is open removes "
        "that autosave file, and the other tab's edits are then in its window only. Nothing was changed.",
        verb, cell, bakcell, save_way);
    }
  } else {
    if(mine && exists && !xctx->backup_ahead) return 1;
    code = "unsaved-not-carried";
    if(nosave) {
      /* the setting is not named here: with it on, the file could not be written either */
      my_snprintf(brief, S(brief), "Not going down: %s (autosave off).", save_brief);
      my_snprintf(msg, S(msg), "%s: not going down. '%s' has unsaved edits and the autosave is off: %s, then "
        "go down again. The way back up would read the saved sheet and lose the edits. Nothing was changed.",
        verb, cell, save_way);
    } else {
      my_snprintf(brief, S(brief), "Not going down: %s, or type set autosave_backup 1.", save_brief);
      my_snprintf(msg, S(msg), "%s: not going down. '%s' has unsaved edits and the autosave is off: %s first, "
        "or type set autosave_backup 1 in the Command window, then go down again. The way back up would read "
        "the saved sheet and lose the edits. Nothing was changed.", verb, cell, save_way);
    }
  }
  /* THE STATUS LINE GETS A SHORT FORM WITH THE WAY OUT FIRST. The line is cut at
   * the window's edge, and at the editor's own window width it holds less than any of the whole
   * sentences up to its first way out. The whole sentence goes to the Command window. Rows P* of
   * tests/headless/test_descend_refused_without_autosave_1951.tcl measure the short forms against
   * the line in pixels. */
  if(walk && walk != 3) { /* issue 2075: a door that asks before its box says it as the way down does */
    tclsetvar("walk_refused_msg", msg);
    return 0;
  }
  descend_set_error(code, NULL, brief, 1);
  statusmsg_refusal_mark(STATUSMSG_REFUSAL_DOWN); /* issue 2174: this line comes down when its cause is gone */
  tclsetvar("descend_refused_msg", msg);
  tclsetvar("descend_refused_brief", brief);
  if(has_x) tcleval("if {[info procs ciw_echo] ne {}} {ciw_echo $::descend_refused_msg error}");
  return 0;
}

int descend_carry_check(const char *verb)
{
  return carry_check(verb, 0);
}

/* ISSUE 1999: MAY A WALK OF THE PRODUCT WRITE THIS SHEET'S AUTOSAVE FILE? Not when a file is
 * beside the cell that is not this window's (the sheet came back from this window's own bytes
 * with another xschem's sheet in that file, level_backup_return(); or another session's file
 * was found there): the walk's own write (`xschem backup write`) would go over that session's
 * unsaved work, where the user's own way down is refused. A file that another tab or window of
 * THIS session holds is not such a file: the walk goes on as it always did (carry_check()).
 * Returns 1 when it may; 0 with the way down's sentence in ::walk_refused_msg. Writes nothing. */
int walk_carry_check(const char *verb)
{
  return carry_check(verb, 1);
}

/* issue 2040: the same question for a door into a new tab or window (`xschem backup foreign
 * <verb> door`): see walk = 2 in carry_check(). Writes nothing. */
int door_carry_check(const char *verb)
{
  return carry_check(verb, 2);
}

/* ISSUE 2075: WOULD THE TAB A DOOR IS ABOUT TO MAKE BE REFUSED FOR THIS SHEET'S AUTOSAVE FILE?
 * Asked by the doors that open a block beside its bench (open_sub_schematic, hi_descend_newwin:
 * newwin_refused_first, xschem.tcl) before their box `Already open`. Returns 1 when the door may
 * go on; 0 when the autosave file of the edited sheet is there and cannot be written: the
 * refusal has then been said as the way down says it (the status line, ::descend_refused_msg,
 * ::descend_refused_brief, the Command window), nothing was written, and no box was put up. */
int door_unwritable_check(const char *verb)
{
  return carry_check(verb, 3);
}

/* ISSUE 2077: CTRL-W IN A TAB THAT SHOWS A BLOCK ASKED ABOUT THE BENCH ANOTHER TAB IS STILL
 * EDITING. A door into a new tab (open_sub_schematic, hi_descend_newwin: xschem.tcl) gives the
 * tab the bench with its unsaved edits, taken from the bench's autosave file, and goes down in
 * it; the way down marks the bench as a level whose edits are in a file of this window
 * (sch_backup_mine[]), so the tab's close counted the bench and asked about it: a sheet the tab
 * does not show, whose edits the first tab holds. `Yes` there saved the bench as the first tab
 * had last autosaved it.
 *
 * level_from_tab(): asked where sch_backup_mine[] is set, for the level being left. 1 when the
 * sheet was taken from an autosave file that another tab or window of this session holds
 * (load_backup_as_1()) and no edit was made in this window since: the level holds nothing of
 * this window's own. An edit moves the count (modify_seq) and the answer is 0; the way back up
 * (go_back()) clears the level's mark, so a tab that went up asks as before. */
int level_from_tab(void)
{
  int r = xctx->backup_from_tab && xctx->backup_from_tab_seq == xctx->modify_seq &&
          level_backup_is_mine();
  /* issue 2077: 1 for a sheet a door gave this window; 2 for a sheet the window
   * came up to that it only carried (go_back(), actions.c), and did not edit while up */
  if(r) r = xctx->backup_from_tab;
  level_unwritten_pending = only_carried_and_no_file(); /* issue 2097: noted by level_backup_note() */
  xctx->backup_from_tab = 0;
  return r;
}

/* THE ONE PLACE THAT READS THE MARK: 1 when level `l` of the window `c` holds nothing of that
 * window's own (it was taken from another tab's file and never edited there). */
static int level_nothing_of_its_own(Xschem_ctx *c, int l)
{
  /* the mark of issue 2077 as that issue built it: 1 (a door's level). The value 2, a level
   * left again after a way up with no edit, is read by carried_level() alone: the silent
   * close of carried_levels_release() and what one tab vouches for another are as they were */
  return c->sch_backup_from_tab[l] == 1;
}

/* 1 when a tab or window OTHER than the current one holds the sheet `file` with unsaved edits
 * of its own: it shows the sheet, marked, or it left the sheet on its way down with its edits
 * in the autosave file and that level is not itself one it took from another tab (two tabs
 * opened by a door do not vouch for each other when the tab that held the edit is gone).
 * Reads only.
 * ISSUE 2101: THE SHEET IS ASKED AS ISSUE 2041 ASKS THE FILE, NOT BY ITS SPELLING. The two
 * names were compared as they are spelled, so with one bench open under two spellings of its
 * path (through a linked folder) the answer was 0: the silent close of a block's tab asked
 * about the bench (carried_levels_release()), the close of a block's tab with the block
 * edited asked about it too (carried_level()), and the way down from a tab that went up fell
 * back to `File > Save first` (carry_check(): also), the save that removes the autosave file
 * the other tab relies on. sheet_same_file() asks backup_same_file() on the two autosave
 * names: one spelling, or one file under two. */
static int sheet_same_file(const char *a, const char *b)
{
  char ba[PATH_MAX], bb[PATH_MAX];
  if(!a || !b || !a[0] || !b[0]) return 0;
  if(!strcmp(a, b)) return 1;
  return backup_file_name(ba, S(ba), a) && backup_file_name(bb, S(bb), b) && backup_same_file(ba, bb);
}

static int sheet_edits_held_elsewhere(const char *file)
{
  Xschem_ctx **ctxs = get_save_xctx();
  Xschem_ctx *c;
  int w, l;

  if(!file || !file[0]) return 0;
  for(w = 0; w < MAX_NEW_WINDOWS; ++w) {
    c = ctxs[w];
    if(!c || c == xctx) continue;
    if(c->modified && c->sch[c->currsch] && sheet_same_file(c->sch[c->currsch], file)) return 1;
    for(l = 0; l < c->currsch && l < CADMAXHIER; ++l) {
      if(c->sch[l] && sheet_same_file(c->sch[l], file) && !level_nothing_of_its_own(c, l) &&
         level_holds_edits(c, l)) return 1;
    }
  }
  return 0;
}

/* issue 2099: 1 when another window or tab went down from the sheet `file` with unsaved edits
 * in its autosave file (sch_backup_mine[]) and no other one shows that sheet with edits. Reads only. */
static int sheet_other_tab_is_below(const char *file)
{
  Xschem_ctx **ctxs = get_save_xctx();
  Xschem_ctx *c;
  int w, l, below = 0;
  for(w = 0; w < MAX_NEW_WINDOWS; ++w) {
    c = ctxs[w];
    if(!c || c == xctx) continue;
    if(c->modified && c->sch[c->currsch] && sheet_same_file(c->sch[c->currsch], file)) return 0;
    for(l = 0; l < c->currsch && l < CADMAXHIER; ++l) {
      if(c->sch_backup_mine[l] && c->sch[l] && sheet_same_file(c->sch[l], file)) below = 1;
    }
  }
  return below;
}

/* ISSUE 2099: WOULD THE WAY DOWN FROM THIS SHEET SPEAK OF ANOTHER TAB? Asked by set_modify()
 * (actions.c) for the sentence of an edit whose autosave file could not be written
 * (autosave_failed_say, xschem.tcl): that sentence named `File > Save` also where the file
 * holds the edits of another tab of this xschem, and the save it named removes that file,
 * with the other tab's edits then in its window only. The two tests are the ones
 * carry_check() makes for its words about the other tab, so that one state has one set of
 * words: a file under this window's name that another tab or window relies on, while that
 * tab holds the sheet with edits of its own (also); or a file that is not this window's and
 * that another tab or window holds (held). Not while load_backup_as() is taking a sheet from
 * that file (backup_being_taken: `xschem load_backup`, a door that opens the sheet itself in a
 * new tab; that tab holds no edit of its own yet, and its way down names the file and File >
 * Save, issue 1992). The way up of a tab that a door opened on a BLOCK is not that road
 * (load_backup_mine()): with the file read-only before its way up, that tab is told the other
 * tab's words when it takes the sheet, as its way down says them. Reads only. */
int autosave_file_is_another_tabs(void)
{
  char bak[PATH_MAX];
  struct stat sb;
  const char *name = xctx->sch[xctx->currsch];
  int r;
  if(!name || !name[0] || !backup_file_name(bak, S(bak), name) || stat(bak, &sb)) return 0;
  if(strcmp(bak, xctx->backup_owned)) r = !backup_being_taken && backup_claimed_elsewhere(bak);
  else r = backup_claimed_elsewhere(bak) && sheet_edits_held_elsewhere(name);
  /* 2: ...and that tab is DOWN IN A BLOCK below this sheet, with no other tab showing the
   * sheet with edits. "Save in the other tab" would save the block there, and the Reload
   * the sentence names next would drop this tab's edit with the other tab's not in the
   * cell: the whole sentence then says to go up to the sheet there first
   * (autosave_failed_tab_way, xschem.tcl). */
  if(r && sheet_other_tab_is_below(name)) r = 2;
  return r;
}

/* `xschem backup carried_release`, asked by Ctrl-w's road before its questions
 * (close_schematic_window, xschem.tcl). Answers 1 only when ALL of this holds: the sheet on
 * screen has no unsaved edit; a level above holds edits; EVERY level above that holds edits
 * is one this window took from another tab and never edited (sch_backup_from_tab[]); and for
 * each of them another tab or window still holds that sheet with its edits
 * (sheet_edits_held_elsewhere()). Then this window gives up its record of those levels
 * (the mark and the bytes it kept; NO FILE IS TOUCHED: the autosave file stays for the tab
 * that holds the edit) and the caller closes the tab with no question. In every other case
 * it answers 0, changes nothing, and the close asks as it always did. */
int carried_levels_release(void)
{
  int i, any = 0;

  if(xctx->modified || xctx->currsch <= 0) return 0;
  for(i = 0; i < xctx->currsch && i < CADMAXHIER; ++i) {
    if(!level_holds_edits(xctx, i)) continue;
    if(!level_nothing_of_its_own(xctx, i) || !sheet_edits_held_elsewhere(xctx->sch[i])) return 0;
    any = 1;
  }
  if(!any) return 0;
  for(i = 0; i < xctx->currsch && i < CADMAXHIER; ++i) {
    if(!level_holds_edits(xctx, i)) continue;
    xctx->sch_backup_mine[i] = 0;
    xctx->sch_backup_from_tab[i] = 0;
    level_backup_forget(xctx, i);
  }
  /* THE SESSION LOG GETS THE WAY UP THE TAB DOES NOT MAKE. The door wrote the way down into
   * the log (`xschem descend -inst ...`; the making of its tab is not in the log), and a
   * close that asks walks the tab up and writes each `xschem go_back 0` before the destroy
   * line. Without those lines a replay of the log ended inside the block, where the session
   * ended on the bench. One line for each level the tab is down; the log line only: the tab
   * is not walked, and nothing else of the session changes.
   * ISSUE 2232: THE LINE BEFORE THEM LETS A REPLAY'S TAB LET GO TOO. Given again, the way up
   * came to the bench with the edits the tab only carries and the destroy line then asked
   * `UNSAVED data: want to exit?`, where the session closed the tab without a word. The line
   * written first is the command a close that asks runs before its own walk (hierarchy_close,
   * xschem.tcl: `xschem backup carried_release above`, carried_levels_let_go()): the tab of
   * the replay gives up its record of the sheets it only carries, no file is touched, the way
   * up shows the bench as its file has it and the destroy line finds nothing to ask about.
   * ISSUE 2292: THE TAB'S OWN LINE STANDS BEFORE THEM. These lines name no tab; given again,
   * they were carried out in whatever tab was in front there. The line of the tab that is
   * closed is written first, the place alone, and the close writes no second one
   * (tab_line_way_up, xschem.tcl). */
  tcleval("catch {tab_line_way_up}");
  log_action("xschem backup carried_release above");
  for(i = 0; i < xctx->currsch && i < CADMAXHIER; ++i) log_action("xschem go_back 0");
  return 1;
}

/* ISSUES 2077 AND 2050 (Ctrl-w and the close button on a tab): THE BLOCK'S TAB WITH THE BLOCK
 * ITSELF EDITED. carried_levels_release() answers 0 there (the sheet on screen
 * holds an edit), so Ctrl-w and the close button on a tab asked about the block and then
 * about the bench that another tab is still editing, and Yes wrote the bench from this tab
 * and removed the autosave file the other tab relies on. The same rule, level by level.
 * carried_level(): `xschem backup carried_level <l>`; 1 when the sheet on level l, above the
 * sheet on screen, holds edits that are nothing of this window's own and that another tab or
 * window still holds (the two tests of carried_levels_release()). Reads only. */
int carried_level(int l)
{
  int only;

  if(l < 0 || l >= xctx->currsch || l >= CADMAXHIER) return 0;
  /* ISSUE 2077, THE SAME RULE AFTER A WAY UP (the tab that holds the edit asks): A BLOCK'S
   * TAB THAT WENT UP TO THE BENCH AND CAME DOWN AGAIN, WITH NOTHING EDITED THERE.
   * go_back() takes issue 2077's mark off, so that tab's close asked about the bench, and
   * Yes wrote it from that tab and removed the autosave file the first tab relies on. Beside
   * that mark (1), a level is one this window ONLY CARRIES when both hold:
   *   issue 2040's mark: sch_backup_tab[] is 3, the level shares one line of edits with
   *     another tab (the way down left the sheet as it was taken from that line's file);
   *   sch_backup_from_tab[] is 2: the window came up to a level it had been given and never
   *     edited, and went down again with no edit in between (go_back(), level_from_tab()).
   * THE SECOND IS NEEDED because issue 2040's mark alone cannot tell "carried and not edited"
   * from "edited here": level_backup_taken() puts 3, from outside, on the level of a window
   * that DID edit the sheet, when another tab takes that sheet byte for byte. That level
   * holds no 2 and asks, as before; so does a level edited while the window was up. */
  only = level_nothing_of_its_own(xctx, l) ||
         (xctx->sch_backup_tab[l] == 3 && xctx->sch_backup_from_tab[l] == 2);
  return level_holds_edits(xctx, l) && only && sheet_edits_held_elsewhere(xctx->sch[l]);
}

/* `xschem backup carried_release above`, asked by a close that asks when its questions are
 * answered and none was cancelled (hierarchy_close, xschem.tcl): this window gives up its
 * record of every such level, as carried_levels_release() does (the mark and the bytes it
 * kept; NO FILE IS TOUCHED), whatever the sheet on screen holds. No log line is written: that
 * close walks the tab up itself, and its walk writes them. Returns how many were let go. */
int carried_levels_let_go(void)
{
  int i, n = 0;

  for(i = 0; i < xctx->currsch && i < CADMAXHIER; ++i) {
    if(!carried_level(i)) continue;
    xctx->sch_backup_mine[i] = 0;
    xctx->sch_backup_from_tab[i] = 0;
    level_backup_forget(xctx, i);
    ++n;
  }
  return n;
}

/* ISSUE 2107: FILE > `Close schematic` AND THE TAB MENU'S `Close tab` FOLLOW CTRL-W'S RULE IN
 * A BLOCK'S TAB (`xschem exit` with no `closewindow` and no `force`; the engine's box
 * `<cells>: UNSAVED data: want to exit?` with OK and Cancel stays their box). Two states were
 * left where the two entries named the bench another tab is still editing:
 *   the tab went up to the bench and came down again with nothing edited: the entries asked
 *     `<bench>: UNSAVED data: want to exit?` where Ctrl-w is silent;
 *   the block itself edited: `<block>, <bench>: ...` where Ctrl-w asks about the block alone.
 * carried_levels_release_wide(): the first state. As carried_levels_release(), with the test
 * Ctrl-w's questions make level by level (carried_level(): issue 2077's mark, or a level
 * left again after a way up with no edit): 1 when the sheet on screen has no unsaved edit, a
 * level above holds edits and EVERY such level is one this window only carries while another
 * tab or window still holds it with its edits. Then the window's record of those levels is
 * let go (NO FILE IS TOUCHED), the session log gets the way up the tab does not make, and
 * the entry closes the tab with no box. In every other case 0 and nothing changed.
 * close_names_own_sheets(): the second state. While it is on (the `exit` arm of the two
 * entries sets it for the time of its question), the engine's box leaves such a level out
 * of the cells it names (ask_drop_unsaved()); Cancel leaves all as it was, OK closes the tab
 * and drops what was named, and the level left out is neither written nor removed. */
static int close_own_sheets_only = 0;
void close_names_own_sheets(int on) { close_own_sheets_only = on; }

int carried_levels_release_wide(void)
{
  int i, any = 0;

  if(xctx->modified || xctx->currsch <= 0) return 0;
  for(i = 0; i < xctx->currsch && i < CADMAXHIER; ++i) {
    if(!level_holds_edits(xctx, i)) continue;
    if(!carried_level(i)) return 0;
    any = 1;
  }
  if(!any) return 0;
  carried_levels_let_go();
  /* the log line only, one for each level the tab is down: see carried_levels_release(); and
   * before them the line that lets a replay's tab let go (issue 2232, there), and before
   * that one the tab's own line (issue 2292, there) */
  tcleval("catch {tab_line_way_up}");
  log_action("xschem backup carried_release above");
  for(i = 0; i < xctx->currsch && i < CADMAXHIER; ++i) log_action("xschem go_back 0");
  return 1;
}

/* Return 1 if the current hierarchy has unsaved edits the user must be warned about
 * before closing/quitting: the current level (xctx->modified) OR any ANCESTOR level
 * on the descend stack whose cellName~ autosave backup still exists. Before B5,
 * descending forced a save so every ancestor was clean-on-disk when you were deep,
 * and checking xctx->modified alone was enough; B5/B6 let you descend past an
 * unsaved parent (edits live in cellName~.sch), so a deep close/quit must look up
 * the WHOLE stack. (Until issue 1959 only the current level was reported with
 * autosave_backup off; see the note in the body.)
 * doc/claude/specs/descend_hierarchy_in_memory.md
 * Issue 1715: an ancestor counts only when THIS session left it with unsaved edits in its ~
 * (xctx->sch_backup_mine[i], recorded at descend). A ~ some other session left beside an ancestor
 * the user never touched is not this hierarchy's unsaved work: go_back() no longer adopts it, so
 * the deep close/quit guard must not report it either. */
int hierarchy_modified(void)
{
  int i;
  if(xctx->modified) return 1;
  /* issue 1959: THE SETTING IS NOT ASKED HERE ANY MORE. A level above is counted by the record
   * the way down made (sch_backup_mine[]: the file is this window's and held the sheet's edits
   * when it was left; descend_carry_check() sees to that since issue 1951) and by the file
   * still standing. With `autosave_backup` switched off inside a block this answered 0, and
   * every close that asks through it (the window's close button, a tab's, a second window's,
   * `xschem exit`) dropped the sheet above with no question, its edit left only in the file. */
  for(i = 0; i < xctx->currsch; i++) {
    if(level_holds_edits(xctx, i)) return 1; /* issue 1999: the file, or the bytes this window kept */
  }
  return 0;
}

/* 1 when a context OTHER than the current one still relies on the "~" file `bak`: it wrote that
 * path last (backup_owned), or it left one of the levels above it with unsaved edits in that
 * file at descend (sch_backup_mine[]). Ownership of a "~" is recorded per context, the file is
 * one per cell: two windows on one cell, or a window opened on an instance of a sheet that has
 * unsaved edits (open_sub_schematic, xschem.tcl: the new window loads that "~" and copies the
 * marks of the levels above), claim the same file. Removing it under the other context left
 * that window reading modified with nothing behind it: its next descend and return loaded the
 * cell from disk, the edit gone, nothing asked. For ask_drop_unsaved() below and for
 * remove_backup_if_owned() (the No of a close or quit, `xschem backup drop`; go_back's No). */
static int backup_claimed_elsewhere(const char *bak)
{
  Xschem_ctx **ctxs = get_save_xctx();
  Xschem_ctx *c;
  char other[PATH_MAX];
  int w, i;

  for(w = 0; w < MAX_NEW_WINDOWS; ++w) {
    int theirs = 0;
    c = ctxs[w];
    if(!c || c == xctx) continue;
    for(i = 0; i < c->currsch; ++i) {
      if(c->sch_backup_mine[i] && c->sch[i] &&
         backup_file_name(other, S(other), c->sch[i]) && backup_same_file(bak, other)) {
        /* issue 2040: a tab whose record says the file holds ANOTHER tab's sheet, or was
         * removed by another tab (sch_backup_tab[]: 1, 2), does not rely on the file, though
         * it may still name the path as the one it wrote last: its way up shows its own
         * bench from the bytes it kept */
        if(!c->sch_backup_tab[i] || c->sch_backup_tab[i] == 3) return 1;
        theirs = 1;
      }
    }
    if(!theirs && backup_same_file(bak, c->backup_owned)) return 1; /* issue 2041: the file, not its spelling */
  }
  return 0;
}

/* issue 1959: DOES A WINDOW OR TAB OF THIS SESSION STILL HOLD THE SHEET WHOSE AUTOSAVE FILE IS
 * `bak`, WITH THE EDITS THE FILE HOLDS? Either the sheet is on a window's way up, left there with
 * its edits in that file (sch_backup_mine[]), or a window shows it, marked, and wrote the file
 * last (backup_owned). The current window counts like the others.
 * NOT the test backup_claimed_elsewhere() makes: that one asks who WROTE the file (it guards a
 * removal), and a window goes on naming a file it wrote after it stopped showing the sheet. The
 * road: an edit on a bench, the way down, Toggle view (the window then shows the block's symbol
 * at the top level): the bench is in no window, its edits are in the file, and the window still
 * names the file. Such a file holds edits nobody sees and is offered like an earlier session's
 * (the user's ruling of 2026-12-07). */
static int backup_held_by_a_window(const char *bak)
{
  Xschem_ctx **ctxs = get_save_xctx();
  Xschem_ctx *c;
  char other[PATH_MAX];
  int w, i;
  /* w == -1 is the current window: with one window open the table of the others is empty */
  for(w = -1; w < MAX_NEW_WINDOWS; ++w) {
    c = (w < 0) ? xctx : ctxs[w];
    if(!c || (w >= 0 && c == xctx)) continue;
    for(i = 0; i < c->currsch; ++i) {
      if(c->sch_backup_mine[i] && c->sch[i] &&
         backup_file_name(other, S(other), c->sch[i]) && backup_same_file(bak, other)) return 1;
    }
    if(c->modified && c->sch[c->currsch] && backup_same_file(bak, c->backup_owned) &&
       backup_file_name(other, S(other), c->sch[c->currsch]) && backup_same_file(bak, other)) return 1;
  }
  return 0;
}

/* issue 1959: for `xschem backup mine`: 1 when a window or tab of this session holds the current
 * cell with the edits its autosave file holds (backup_held_by_a_window()). The offer of an
 * earlier session's file at an open (xschem_recover_backup, xschem.tcl) is made only for a file
 * that is not, so that the question never offers, and its No never removes, the unsaved edits of
 * a tab beside this one. */
int backup_is_this_sessions(void)
{
  char bak[PATH_MAX];
  const char *name = xctx->sch[xctx->currsch];
  if(!name || !name[0] || !backup_file_name(bak, S(bak), name)) return 0;
  return backup_held_by_a_window(bak);
}

/* issue 1959: for `xschem backup disown`, asked by the offer before its question: the autosave
 * file beside the current cell is held by no window, so every window that still names it as the
 * file it wrote last gives that up. From here on it is an earlier session's file: a window that
 * wrote it once must not remove it at its own next clear or close (drop_owned_backup(),
 * remove_backup_if_owned()), under the tab that took it or with the user's Cancel standing.
 * Nothing is done for a file a window holds. Removes and writes nothing. */
void backup_disown_unheld(void)
{
  Xschem_ctx **ctxs = get_save_xctx();
  char bak[PATH_MAX];
  const char *name = xctx->sch[xctx->currsch];
  int w;
  if(!name || !name[0] || !backup_file_name(bak, S(bak), name)) return;
  if(backup_held_by_a_window(bak)) return;
  if(!strcmp(bak, xctx->backup_owned)) xctx->backup_owned[0] = '\0';
  for(w = 0; w < MAX_NEW_WINDOWS; ++w) {
    if(ctxs[w] && backup_same_file(bak, ctxs[w]->backup_owned)) ctxs[w]->backup_owned[0] = '\0';
  }
}

/* issue 1960: A SAVE THAT COULD NOT OPEN ITS FILE FOR WRITING SAYS WHICH FILE AND THE WAY OUT. The
 * alert read `file opening for write failed!` and nothing else, also on the proposal of the
 * Save as form. The words are save_unwritable_alert's (xschem.tcl); the old ones stand when that
 * proc is not there. */
static void save_failed_alert(const char *name)
{
  tclsetvar("save_unwritable_file", name ? name : "");
  tcleval("if {[info procs save_unwritable_alert] ne {}} {save_unwritable_alert $save_unwritable_file} "
          "else {alert_ {file opening for write failed!} {}}");
}

/* THE ONE QUESTION EVERY CLOSE ASKS: "<cells>: UNSAVED data: want to exit?", for the current
 * context. Asked by every door that drops a schematic without saving it: destroy_window(),
 * destroy_tab(), destroy_all_windows() and destroy_all_tabs() (xinit.c), the arms of `xschem
 * exit` and `xschem ask_unsaved` (scheduler.c). Each of them tests hierarchy_modified() first;
 * this function is what they ask with. Returns 1 for OK, and leaves "ok" or "cancel" as the Tcl
 * result, which is what its callers read.
 *
 * WHICH CELLS IT NAMES (issue 1783, item 5). The question used to name the cell on screen,
 * whichever cell held the edit: a window on a parent sheet, edited, then descended into a clean
 * child asked about the child. hierarchy_modified() answers for the current level AND for every
 * level above it whose edits this session left in its "~" backup at descend; the question now
 * names exactly those, the one on screen first, then upwards, separated by ", ". With only the
 * level on screen modified the text is what it was.
 *
 * WHAT OK DROPS (the user's ruling of 2026-11-28 on issue 1720). OK means "drop these edits",
 * so the "~" files that hold them go too, as No at Quit's "Save changes before quitting?" has
 * always done (hierarchy_close, xschem.tcl): a "~" left beside a cell means a crash, and the next
 * open of that cell offers it back (spec B8, doc/claude/specs/descend_hierarchy_in_memory.md).
 * Three limits, each a way OK could otherwise remove work nobody agreed to drop:
 *  - only the files of the cells the question NAMED. Since issue 1959 the levels above are
 *    named whatever `autosave_backup` says at close time (the record of the way down vouches
 *    for them), so their files go as with the autosave on (row B7);
 *  - only files this session wrote (issue 1486): a level above by xctx->sch_backup_mine[], the
 *    level on screen by xctx->backup_owned (rows B4, B6);
 *  - not a file another open window or tab still relies on: backup_claimed_elsewhere() (row B5).
 * Cancel removes nothing. Nothing is removed either when the context that was asked about is no
 * longer the current one when the answer comes back: a script can close it, or switch away,
 * while the dialog is up, and the files of whatever context is current then are not this
 * question's to remove (row N4).
 * Rows: bands B and H and row N4 of tests/headless/test_close_other_window_1720.tcl. */
int ask_drop_unsaved(void)
{
  char *msg = NULL;
  char bak[PATH_MAX];
  char named[CADMAXHIER]; /* 1 for each level above the one on screen that the question names */
  int named_cur = 0;      /* 1 when it names the level on screen */
  int i, ok;
  Xschem_ctx *asked = xctx;

  for(i = 0; i < CADMAXHIER; ++i) named[i] = 0;
  if(xctx->modified) {
    named_cur = 1;
    my_strdup2(_ALLOC_ID_, &msg, get_cell_w_ext(xctx->sch[xctx->currsch], 0));
  }
  /* issue 1959: whatever `autosave_backup` says now, as hierarchy_modified() counts them */
  {
    for(i = xctx->currsch - 1; i >= 0; --i) {
      /* issue 1999: also a level whose file went without this process' doing and whose bytes
       * this window still holds (level_holds_edits()): OK drops those bytes, as answered */
      if(level_holds_edits(xctx, i)) {
        /* issue 2107: at the two entries that follow Ctrl-w's rule, not a sheet this tab only
         * carries while another tab still holds it with its edits (close_names_own_sheets()) */
        if(close_own_sheets_only && carried_level(i)) continue;
        named[i] = 1;
        if(msg) my_strcat(_ALLOC_ID_, &msg, ", ");
        my_strcat(_ALLOC_ID_, &msg, get_cell_w_ext(xctx->sch[i], 0));
      }
    }
  }
  /* asked with nothing to name (a caller that did not test hierarchy_modified()): the cell on screen */
  if(!msg) my_strdup2(_ALLOC_ID_, &msg, get_cell_w_ext(xctx->sch[xctx->currsch], 0));
  my_strcat(_ALLOC_ID_, &msg, ": UNSAVED data: want to exit?");
  /* through a variable: a cell name is data, never script */
  tclsetvar("unsaved_prompt_msg", msg);
  my_free(_ALLOC_ID_, &msg);
  tcleval("tk_messageBox -type okcancel -parent [xschem get topwindow] -message $unsaved_prompt_msg");
  ok = !strcmp(tclresult(), "ok");
  if(ok && xctx == asked) {
    for(i = 0; i < xctx->currsch; ++i) {
      if(named[i] && backup_file_name(bak, S(bak), xctx->sch[i])) {
        /* issue 1999: a level above as the level on screen below: not a file that something
         * else has replaced since this window left the level (level_backup_as_noted()) */
        if(!backup_claimed_elsewhere(bak) && level_backup_as_noted(xctx, i, bak)) {
          xunlink(bak);
          level_backup_removed_here(bak);
          backup_part_sweep(bak);
        }
        if(!strcmp(bak, xctx->backup_owned)) xctx->backup_owned[0] = '\0';
        xctx->sch_backup_mine[i] = 0;
        level_backup_forget(xctx, i);
      }
    }
    if(named_cur && xctx->sch[xctx->currsch] &&
       backup_file_name(bak, S(bak), xctx->sch[xctx->currsch]) && !strcmp(bak, xctx->backup_owned)) {
      /* issue 1980: the level on screen, as remove_backup_file_if_owned(): not a file that
       * something else has replaced since this session wrote it (backup_is_as_noted()) */
      if(!backup_claimed_elsewhere(bak) && backup_is_as_noted(bak)) {
        xunlink(bak);
        level_backup_removed_here(bak); /* issue 1999 */
        backup_part_sweep(bak);
      }
      xctx->backup_owned[0] = '\0';
    }
  }
  Tcl_SetResult(interp, ok ? "ok" : "cancel", TCL_STATIC);
  return ok;
}

/* issue 1974: the alert of a save whose WRITE failed (the file was opened, and not every byte
 * went in: a full disk, a quota), or whose new file could not be made on a full disk. cut = 1:
 * the write was in place and the file on the disk may be cut. had = 0: there was no file
 * under the name (nothing is said about a last good save). err: an errno that is not "no
 * space" and not a quota is said as the system says it. The words are
 * save_write_failed_alert's (xschem.tcl). */
static void save_write_failed_alert(const char *name, int cut, int had, int err)
{
  tclsetvar("save_unwritable_file", name ? name : "");
  tclsetvar("save_write_cut", cut ? "1" : "0");
  tclsetvar("save_write_had", had ? "1" : "0");
#ifdef EDQUOT
  if(err == EDQUOT) err = 0;
#endif
  tclsetvar("save_write_why", (err && err != ENOSPC) ? strerror(err) : "");
  tcleval("if {[info procs save_write_failed_alert] ne {}} "
          "{save_write_failed_alert $save_unwritable_file $save_write_cut $save_write_had $save_write_why} "
          "else {alert_ {file write failed!} {}}");
}

/* ISSUES 1974 AND 1975: THE ROAD OF A WRITE THAT GOES BESIDE THE FILE, in one place, for the
 * save (save_schematic()), Make schematic from symbol (create_sch_from_sym()) and the schematic
 * made from a selection (make_schematic()). The rule: the new road is never worse for the file
 * than the write in place that was there before. What it cannot keep goes in place, and a disk
 * that is full never goes in place.
 * beside_open() answers the stream to write, or NULL (w->refused says why; nothing was touched):
 *   - a file that cannot be written (read-only) is refused, as the open for writing refused it;
 *   - a symbolic link is kept: the part file is made beside the file the link leads to;
 *   - THE FILE ITSELF STAYS (w->keep), and still nothing is written into it before the new
 *     content is whole: a file with a second name (hard link), a file of another user, a part
 *     file that cannot take the file's GROUP (the user is not in it). The sheet goes to the
 *     part file like any other; beside_close() then puts its bytes in place. On a full disk
 *     the part file is what fails, and the file is as it was;
 *   - IN PLACE, through the name, as before this issue: a file that is not a plain file, a
 *     link that leads nowhere, a name too long for a part name, and a folder that takes no new
 *     file: the open of the part file answered EACCES, EPERM, EROFS or ENAMETOOLONG;
 *   - any other answer of that open while a file stands under the name (ENOSPC, EDQUOT: a disk
 *     with no room left for one more name) REFUSES: w->refused = 2. It used to go in place,
 *     which empties the saved file first, on exactly the disk this is about.
 * beside_close() takes what the caller's checks of the stream gave (ok) and answers 1 when the
 * name holds the new content. Beside: a write that failed removes the part file (the file is as
 * it was); a whole part file gets the file's permission bits and is renamed over it; when THAT
 * fails (a file that is a mount point, a file system that refuses the rename) the part file is
 * read back, removed, and its bytes are written in place, checked as a write in place is. In
 * place: a write that failed may have cut the file (w->cut). */
static FILE *beside_open(const char *name, Beside_write *w)
{
  FILE *fd = NULL;

  w->beside = 0; w->keep = 0; w->refused = 0; w->err = 0; w->cut = 0; w->part[0] = '\0';
  w->id.known = 0;
  w->id.fd = -1; w->look = 0; /* issue 2219 */
  w->exists = !stat(name, &w->old);
  my_strncpy(w->target, name, S(w->target));
#ifdef __unix__
  {
    /* a symbolic link: asked of Tcl (save_link_target, xschem.tcl). "" not a link, "-" a link
     * that leads nowhere (written in place, through it), else the file it leads to */
    const char *lt;
    w->beside = 1;
    tclsetvar("save_unwritable_file", name);
    tcleval("if {[info procs save_link_target] ne {}} {save_link_target $save_unwritable_file} "
            "else {set save_unwritable_kind -}");
    lt = tclresult();
    if(!strcmp(lt, "-")) w->beside = 0;
    else if(lt[0]) my_strncpy(w->target, lt, S(w->target));
  }
  if(w->exists) {
    if(!S_ISREG(w->old.st_mode)) w->beside = 0;
    else if(w->old.st_nlink > 1 || w->old.st_uid != geteuid()) w->keep = 1;
    /* issue 1960: a file that cannot be written is refused, as the open for writing did */
    if(!file_writable(name)) { w->refused = 1; w->err = EACCES; return NULL; }
  }
#endif
  if(w->beside && !backup_part_name(w->part, S(w->part), w->target)) w->beside = 0;
  /* issue 1990: made new, for this write alone, no link followed; readable by its owner alone
   * from the first moment where a file stands under the name (part_open_new()) */
  {
    int nogroup = 0, bits = 0;
#ifdef __unix__
    /* the file's group and its permission bits from the start, given through the descriptor.
     * A part file that takes the file's place has the file's exact bits (the write goes
     * through the descriptor that is open, whatever the bits say); one whose bytes are read
     * back and put in place (w->keep: a file with a second name, another user's) has the
     * owner's read and write bits added. Where the group cannot be given the file itself
     * stays (w->keep), and the part file is its owner's alone */
    if(w->exists) {
      bits = (int)(w->old.st_mode & 07777);
      if(w->keep) bits |= S_IRUSR | S_IWUSR;
    }
#endif
    if(w->beside) fd = part_open_new(w->part, w->exists ? &w->old : NULL, bits, &w->id, &nogroup);
    if(nogroup) w->keep = 1;
  }
  if(w->beside && !fd) {
    int e = errno;
    int full = (e == ENOSPC);
#ifdef EDQUOT
    if(e == EDQUOT) full = 1;
#endif
    /* a folder that takes no new file while the file itself can be opened: in place, as
     * before. With no file under the name nothing can be cut: in place too, unless the disk
     * is full (the same answer would come, with the wrong words) */
    if(e == EACCES || e == EPERM || e == EROFS || e == ENAMETOOLONG || (!w->exists && !full)) {
      w->beside = 0;
    } else {
      w->refused = 2; w->err = e;
      return NULL;
    }
  }
  if(!fd && !(fd = fopen(name, "w"))) { w->refused = 1; w->err = errno; return NULL; }
  return fd;
}

/* issue 1990: THE LAST EXACT BITS OF A SAVE, THROUGH THE STREAM, BEFORE IT IS CLOSED. Called by
 * the three writers after their last byte. The part file got the file's bits when it was made;
 * the system takes the set-user-id and set-group-id bits off a file that is written, so the
 * exact bits are given once more here, to the descriptor the stream holds and only when that
 * descriptor is the plain file part_open_new() made (not the stand-in of the suites). Nothing
 * for a write in place or for a file that itself stays (its bytes are put in place). */
static void beside_last_bits(FILE *fd, Beside_write *w)
{
#ifdef __unix__
  struct stat sb;
  if(!fd || !w->beside || w->keep || !w->exists || !w->id.known) return;
  if(fstat(fileno(fd), &sb) || !S_ISREG(sb.st_mode) ||
     sb.st_dev != w->id.st.st_dev || sb.st_ino != w->id.st.st_ino) return;
  if(fchmod(fileno(fd), w->old.st_mode & 07777)) { /* the bits it was made with stand */ }
#else
  (void)fd; (void)w;
#endif
}

static int beside_close(const char *name, Beside_write *w, int ok)
{
  int placed = 1;
  /* issue 2219: w->id.fd holds the made file open through the look below and, for a caller that
   * looks once more (w->look), through the rename; every other road gives it back here */
  if(!w->beside) {
    part_id_done(&w->id);
    if(!ok) w->cut = 1;
    return ok;
  }
  if(!ok) {
    part_id_done(&w->id);
    xunlink(w->part); /* never left behind: the file is the one of the last good write */
    return 0;
  }
  /* issue 1990: the name must still be the file that was made for this write before it is read
   * back, given its last bits or renamed (part_is_ours()): what stands there instead is taken
   * away, and the file is as it was */
  if(!part_is_ours(w->part, &w->id)) {
    part_id_done(&w->id);
    xunlink(w->part);
    w->err = 0;
    return 0;
  }
  if(w->keep) placed = 0;
  else {
#ifndef __unix__
    if(w->exists) xunlink(w->target); /* a rename onto a file that exists fails there */
#endif
    /* its permission bits were given through the descriptor (beside_open(), beside_last_bits()):
     * nothing is given by the name here */
    if(placed && rename(w->part, w->target)) placed = 0;
    if(!placed) w->err = errno;
    /* issue 2219: A RENAME THAT IS REFUSED WHILE THE MADE FILE IS HELD OPEN IS TRIED ONCE MORE
     * WITH THE FILE LET GO. A file system that will not rename a file that is open then renames
     * as it did before the file was held (and the caller's look after it goes by device and
     * number alone, as where no second descriptor could be had). A rename that fails again goes
     * on below, as a rename that failed always did. The checks' door is read once more between
     * the two tries, for a suite that opens the folder again there; nothing is done with it. */
    if(!placed && w->id.fd >= 0) {
      part_id_done(&w->id);
#ifdef __unix__
      (void)Tcl_GetVar(interp, "part_last_look_for_test", TCL_GLOBAL_ONLY);
#endif
      if(!rename(w->part, w->target)) { placed = 1; w->err = 0; }
      else w->err = errno;
    }
  }
  if(!placed) {
    /* the new file is whole and must not, or cannot, take the file's place: its bytes go in
     * place (part_bytes_in_place(): the part file is removed first, so the room it took is
     * there for them) */
    int r;
    part_id_done(&w->id); /* issue 2219: let go first, or the removed file keeps its room */
    r = part_bytes_in_place(w->part, name, 0, NULL, 0);
    if(!r) return 0; /* the file is as it was */
    w->beside = 0;
    if(r < 0) { w->cut = 1; return 0; }
    backup_part_sweep(w->target); /* what a killed process left beside the file */
    return 1;
  }
  backup_part_sweep(w->target); /* what a killed process left beside the file */
  if(!w->look) part_id_done(&w->id); /* issue 2219: nobody looks again */
  return 1;
}

/* ISSUE 2036 -- ONE MORE LOOK AT THE CELL'S NAME AFTER THE FILE IS PUT IN PLACE. beside_close()
 * looks at the hidden name right before the rename (part_is_ours()); a link put under that
 * name in the instant between that look and the rename was renamed into the cell's place:
 * the cell was then a link to a file elsewhere, the file that was written was gone with the
 * swapped name, and the save was called good (the answer 1, the `*` taken off) while the sheet
 * was in no file. Now the name the save was asked for is asked once more what it leads to,
 * and that must be the file this save made: by what the open file was (its device and file
 * number, taken from the descriptor when it was made), not by a path. Issue 2219: the file is
 * STILL HELD OPEN at this look (w->id.fd; save_schematic() gives it back right after), or a
 * file made by another program in the name's place could be given the number. 1: it is, or the write
 * went in place, or no identity was taken (the other platform). 0: something else stands
 * under the name, or nothing; save_schematic() then answers 0, keeps the `*`, the autosave
 * file and the window's name, and says so (save_not_in_place_alert()). NOTHING IS REMOVED OR
 * WRITTEN by the look: what stands under the name is another writer's.
 * Only the save asks (save_schematic()); the autosave write and the other writers of
 * beside_close() are as they were.
 * THE CHECKS' DOOR: the Tcl variable ::save_last_look_for_test is read here and nothing is
 * done with it. A suite puts a read trace on it to swap the name at this very call, as issue
 * 1990's checks do with ::part_file_full_for_test. Nothing in the product sets it. */
static int save_name_holds_it(const char *name, const Beside_write *w)
{
#ifdef __unix__
  Tcl_StatBuf sb;
  if(!w->beside || !w->id.known) return 1;
  (void)Tcl_GetVar(interp, "save_last_look_for_test", TCL_GLOBAL_ONLY);
  if(name_stat(name, &sb)) return 0;
  return S_ISREG(sb.st_mode) && sb.st_dev == w->id.st.st_dev && sb.st_ino == w->id.st.st_ino;
#else
  (void)name; (void)w;
  return 1;
#endif
}

/* issue 2036: the sentence of a save whose file is not under the cell's name after it was
 * put there (save_not_in_place_alert, xschem.tcl) */
static void save_not_in_place_alert(const char *name)
{
  tclsetvar("save_unwritable_file", name ? name : "");
  tcleval("if {[info procs save_not_in_place_alert] ne {}} "
          "{save_not_in_place_alert $save_unwritable_file} "
          "else {alert_ {the file is not under its name after the save!} {}}");
}

/* issue 1974: does the sheet in the window hold nothing at all? */
static int sheet_is_empty(void)
{
  int c;
  if(xctx->instances || xctx->wires || xctx->texts) return 0;
  for(c = 0; c < cadlayers; ++c)
    if(xctx->rects[c] || xctx->lines[c] || xctx->polygons[c] || xctx->arcs[c]) return 0;
  return 1;
}

/* issue 1974: does the file hold a design, that is at least one object line (a device, a wire,
 * a text, a line, a box, a polygon, an arc)? A file that cannot be read holds none. */
static int file_holds_objects(const char *name)
{
  FILE *f = fopen(name, "r");
  int ch, bol = 1, found = 0, depth = 0;
  if(!f) return 0;
  while((ch = fgetc(f)) != EOF) {
    if(ch == '\\') { if(fgetc(f) == EOF) break; bol = 0; continue; }
    if(ch == '{') depth++;
    else if(ch == '}') { if(depth > 0) depth--; }
    if(bol && depth == 0 && strchr("CNTLBPA", ch)) {
      int nx = fgetc(f);
      if(nx == ' ') { found = 1; break; }
      if(nx == EOF) break;
      if(nx == '{') depth++;
      bol = (nx == '\n');
      continue;
    }
    bol = (ch == '\n');
  }
  fclose(f);
  return found;
}

/* ISSUE 1974: THE SAVED FILE IS WRITTEN BESIDE THE OLD ONE, CHECKED, AND ONLY THEN TAKES ITS
 * PLACE. save_schematic() opened the cell's file for writing, which emptied it first, checked
 * neither the write nor the close, and then cleared the `*` and removed the autosave file
 * whatever had happened: on a full disk the saved design was cut (or emptied) under a clean
 * title, and the only other copy of the edits was removed. Now, as write_backup() does for the
 * autosave file since issue 1958: the sheet goes to a hidden part file beside the cell
 * (backup_part_name(): /p/cell.sch -> /p/.cell.sch.<pid>.part), is flushed and closed, takes the
 * old file's permission bits, and only a whole file is renamed over the saved one. Anything that
 * fails removes the part file, says so (save_write_failed_alert()) and answers 0: the saved
 * file, the `*`, the autosave file and the sheet are as they were.
 *   - a saved file that cannot be written (read-only) is refused before anything is written,
 *     with issue 1960's alert, as the open for writing refused it: a rename needs only the
 *     folder and would have replaced it silently;
 *   - a symbolic link is kept: the part file is made beside the file the link leads to, and
 *     renamed over that file;
 *   - written IN PLACE, as before this issue but with the write checked and said: a file with
 *     more than one name (hard links: a rename would leave the other names on the old content),
 *     a file of another user (a rename would change its owner), a link that leads nowhere, and
 *     a folder that takes no new file. A write that fails there can cut the file; the alert
 *     says so, and the `*` and the autosave file stay;
 *   - a part file left by a process that was killed is removed at the next good save of that
 *     cell (backup_part_sweep()).
 * THE QUESTION BEFORE AN EMPTY SHEET GOES OVER A DESIGN: with a display, and when no file is
 * being read as a script (typed_by_hand, xschem.tcl: a menu, a key, the toolbar, a command typed
 * in the Command window), a sheet with nothing on it is not written over a file that holds
 * objects without asking; the default is No. Not asked when the file holds no object either.
 * ISSUE 1975: A SAVE UNDER ANOTHER NAME THAT FAILS LEAVES THE WINDOW UNDER ITS OLD NAME. The
 * new name was taken before the file was opened; it is taken back on every failure, and the
 * title is set to it only after the file is written. */
/* issue 1974: did the last save_schematic() answer 0 because the file could not be opened or
 * written (1), or because the question before an empty sheet goes over a design was answered
 * No (2), or the question about another tab's save (3, issue 2096), or "Has been changed since
 * opening. Save anyway?" (4, issue 2096: it answered 0 here, and a door that puts another sheet
 * in the window went on)? 0: nothing was to do. Read by save() (actions.c): a Yes whose save
 * did not happen stops the door that asked. */
static int save_did_fail = 0;
int save_schematic_failed(void) { return save_did_fail; }
/* issue 2096: for a door that reads the answer after its own save(): what an earlier save left */
void save_schematic_failed_forget(void) { save_did_fail = 0; }

/* ISSUE 2096 -- THE SAVE ASKS WHEN ANOTHER TAB OF THIS XSCHEM SAVED THE FILE SINCE THIS TAB READ
 * IT. Two tabs (or windows) on one cell each hold a sheet of their own, and a save wrote the
 * sheet of the tab that saved over the file whatever another tab had saved there meanwhile. The
 * one question that could come, `Has been changed since opening.` / `Save anyway?` below, rests
 * on the file's time in whole seconds as the tab knew it, and it does not come when the tab took
 * the time anew without reading the file (load_backup_as_1(): the way up of a level that shares
 * its line of edits with another tab takes the time of that moment), nor when the two saves
 * fall in one second. A saved edit was written over with nothing asked.
 * What the session itself knows is noted instead: a save that worked tells every OTHER tab that
 * holds the same file, as the sheet it shows or as a level above it (save_tell_other_tabs():
 * xctx->sch_saved_elsewhere[]; two spellings of one file are one file, backup_same_file()). The
 * note of a level is taken off when the tab reads that file (load_schematic()) or writes it
 * (here); a level that comes back from its autosave file or from the bytes kept is still the
 * older sheet and keeps it (load_backup_as_1(), level_backup_return()), and a tab that takes
 * its sheet from a file another tab wrote is as old as that tab's sheet (backup_note_identity(),
 * backup_holder_saved_elsewhere()). The note travels with the levels into a new tab
 * (copy_hierarchy_data()).
 * save_schematic() asks before it writes such a sheet over the file (save_saved_elsewhere_ask,
 * xschem.tcl: the file is named; Yes writes this tab's sheet; No, Escape and the box closed by
 * its corner write nothing, leave the `*` and stop the door that asked, as a save that failed
 * does). ONE question per save: this one comes whenever the session knows that another tab
 * saved the file, at any pace; `Has been changed since opening.` comes only for a change no tab
 * of this session is known to have made. Asked only of a hand in a session with a display; a
 * script, and a session with no display, are not asked: nothing is written and one line says
 * so (issue 2453; `xschem save anyway` writes). */
static int save_was_declined = 0; /* the last save was answered No at one of the two questions; 2: Reload from disk (issue 2453) */
int save_schematic_declined(int clear)
{
  int was = save_was_declined;
  if(clear) save_was_declined = 0;
  return was;
}

/* ISSUE 2098 -- AFTER A No AT ONE OF THE SAVE'S TWO QUESTIONS THE TAB'S EDIT IS IN A FILE AGAIN.
 * Two tabs on one bench, an edit in each; one tab saves, and that save removes the bench's
 * autosave file. The other tab's save then asks (the question above, or `Save anyway?`), and a
 * No left that tab on its sheet with its `*` and with no autosave file: the edit the No was
 * said to keep was in the window alone until the next edit or way down wrote the file, and a
 * crash in between lost it. So at Quit, at Ctrl-w, at the window's close button, at Ctrl-s, at
 * File > Save, at the way up and at every other door whose save asks.
 * Now the No writes the tab's autosave file, by the writer of a moment that is no edit
 * (write_backup_leaving(): what is in hand stays out, the marks of a sheet taken from another
 * tab stay). Only when NOTHING stands under the autosave file's name: a file that is there is
 * this tab's own (it holds the sheet, or the sentence of the edit it does not hold was said),
 * another tab's or another xschem's, and is left as it is. Nothing is written when the sheet
 * holds no edit, with the autosave off, or for a sheet with no name. NOR FOR A TAB THAT ONLY
 * CARRIED THE SHEET (sheet_only_carried(), issue 2097's rule): it holds nothing of its own,
 * and its sheet is older than what the other tab saved, so it keeps its marks and no file;
 * a file of that sheet would be offered at the next start as edits newer than the cell.
 * A write that fails says the sentence of an edit whose autosave failed (autosave_failed_say,
 * xschem.tcl), once. Called with the context the question was asked in still current. */
static void backup_after_declined_save(void)
{
  char bak[PATH_MAX];
  struct stat sb;
  const char *name = xctx->sch[xctx->currsch];
  int ahead;

  if(!xctx->modified || !name || !name[0]) return;
  if(!tclgetboolvar("autosave_backup") || !backup_file_name(bak, S(bak), name)) return;
  if(sheet_only_carried(bak)) return; /* nothing of this tab's own is on the sheet: no older bench in a file */
  if(!stat(bak, &sb)) return;
#ifdef __unix__
  if(name_is_link(bak)) return; /* a link that leads nowhere: not written through, not replaced here */
#endif
  ahead = xctx->backup_ahead;
  if(write_backup_leaving()) return;
  xctx->backup_ahead = 1;
  if(!ahead && backup_last_write_failed() && !backup_last_write_repeat()) {
    tclsetvar("save_unwritable_file", name);
    tclsetvar("autosave_failed_why", backup_last_write_why());
    tclsetvar("autosave_failed_sys", backup_last_write_sys());
    tclsetvar("autosave_failed_tab", my_itoa(autosave_file_is_another_tabs()));
    tcleval("if {[info procs autosave_failed_say] ne {}} {catch {autosave_failed_say $save_unwritable_file}}");
  }
}

/* ISSUE 2453 -- HAS THE FILE OF THE SHEET ON SCREEN CHANGED SINCE THIS WINDOW READ OR WROTE IT?
 * One answer for the three places that ask: the mark of a sheet at an event (callback()), the
 * save that is forced (save(), actions.c) and the question before the write (save_schematic()).
 * Each compared the file's time in whole seconds: what another program wrote within the second of
 * this window's own read or save was written over with nothing asked, and a file that only got a
 * new time (touched, or put back with the same bytes) was asked about.
 * Noted at every read of the cell (load_schematic()) and every write (save_schematic()): what
 * stat() says, the nanoseconds, and a sum of the bytes. Unchanged where stat() says the same;
 * else the bytes decide, so a disk with a coarse clock, a disk that drops the nanoseconds later,
 * and a server's clock put no question. The bytes are read only when stat() moved. A
 * window with no note of this file (a sheet that came from its autosave file, a level copied into
 * a new tab, a generator) is asked as before, by the seconds. */
static unsigned int sheet_name_hash(const char *s)
{
  unsigned int h = 2166136261U;
  for(; *s; ++s) h = (h ^ (unsigned char)*s) * 16777619U;
  return h ? h : 1;
}

static int sheet_file_sum(const char *name, unsigned int *sum)
{
  char b[16384];
  size_t n, i;
  FILE *fd = fopen(name, "rb");
  unsigned int h = 2166136261U, g = 5381U;
  if(!fd) return 0;
  while((n = fread(b, 1, S(b), fd)) > 0) {
    for(i = 0; i < n; ++i) { h = (h ^ (unsigned char)b[i]) * 16777619U; g = g * 33U + (unsigned char)b[i]; }
  }
  i = ferror(fd) ? 1 : 0;
  fclose(fd);
  sum[0] = h; sum[1] = g;
  return !i;
}

/* the file of the sheet on screen is read or written now; `name` NULL: nothing is known of it */
static void sheet_file_note(const char *name)
{
  int l = xctx->currsch;
  struct stat sb;
  if(l < 0 || l >= CADMAXHIER) return;
  xctx->sch_seen_name[l] = 0;
  if(!name || !name[0] || stat(name, &sb) || !S_ISREG(sb.st_mode) || !sheet_file_sum(name, xctx->sch_seen_sum[l])) return;
  xctx->sch_seen_st[l] = sb;
  xctx->sch_seen_nsec[l] = backup_stat_nsec(&sb);
  xctx->sch_seen_time[l] = sb.st_mtime;
  xctx->sch_seen_name[l] = sheet_name_hash(name);
}

/* issue 2453: `xschem save anyway` (what 1 before the save, 0 after it) writes over a changed file
 * with nothing asked: the line the session log holds of a save whose question was answered
 * `Save anyway`, and the way of a script. what -1: was the last save such a one? */
static int save_over_on = 0;
static int save_over_done = 0;
int save_over_changed(int what)
{
  if(what >= 0) { save_over_on = what; if(what) save_over_done = 0; return what; }
  what = save_over_done;
  save_over_done = 0;
  return what;
}

/* the note is of this very sheet: its file, read or written at the time the window keeps */
static int sheet_note_valid(int l)
{
  return xctx->sch_seen_name[l] && xctx->sch_seen_time[l] == xctx->time_last_modify &&
         xctx->sch[l] && xctx->sch_seen_name[l] == sheet_name_hash(xctx->sch[l]);
}

int sheet_file_changed(void)
{
  int l = xctx->currsch;
  const char *name = (l >= 0 && l < CADMAXHIER) ? xctx->sch[l] : NULL;
  struct stat sb;
  unsigned int sum[2];

  if(!name || !name[0] || !xctx->time_last_modify || stat(name, &sb)) return 0;
  if(!sheet_note_valid(l)) return xctx->time_last_modify != sb.st_mtime;
  if(sb.st_mtime == xctx->sch_seen_st[l].st_mtime && backup_stat_nsec(&sb) == xctx->sch_seen_nsec[l] &&
     sb.st_size == xctx->sch_seen_st[l].st_size && sb.st_ino == xctx->sch_seen_st[l].st_ino &&
     sb.st_dev == xctx->sch_seen_st[l].st_dev) return 0;
  if(!S_ISREG(sb.st_mode)) return xctx->time_last_modify != sb.st_mtime; /* a device, a pipe: not read */
  if(sb.st_size != xctx->sch_seen_st[l].st_size) return 1;
  if(!sheet_file_sum(name, sum)) return xctx->time_last_modify != sb.st_mtime;
  if(sum[0] != xctx->sch_seen_sum[l][0] || sum[1] != xctx->sch_seen_sum[l][1]) return 1;
  xctx->sch_seen_st[l] = sb; /* the same bytes: not read again until stat() moves again */
  xctx->sch_seen_nsec[l] = backup_stat_nsec(&sb);
  return 0;
}

/* ISSUE 2453 -- THE READS THAT STAND IN THE UNDO LIST. The file is read again and the list stays: a
 * step from below that place holds a sheet from before the change that was read. Every read on the
 * list is noted, rising: a save writes one of those older sheets over the newest reads (they are in no
 * file then, and their places go), and the change of an earlier read, which that sheet does hold, is
 * still missing below its own place. */
static int undo_reread_above(void) /* whose change the sheet on screen is without: 2, 4 or 0 */
{
  Undo_reread *r = &xctx->undo_reread;
  return r->n && r->at[r->n - 1] > xctx->cur_undo_ptr ? r->who[r->n - 1] : 0;
}

static void undo_reread_note(int at, int who) /* the places above the sheet on screen go, `at` comes (0: none) */
{
  Undo_reread *r = &xctx->undo_reread;
  while(undo_reread_above()) --r->n;
  if(!at) return;
  if(r->n && r->at[r->n - 1] == at) --r->n;
  if(r->n == UNDO_REREAD_MAX) { /* the oldest is below the last step the list keeps */
    memmove(r->at, r->at + 1, (UNDO_REREAD_MAX - 1) * sizeof(r->at[0]));
    memmove(r->who, r->who + 1, (UNDO_REREAD_MAX - 1) * sizeof(r->who[0]));
    --r->n;
  }
  r->at[r->n] = at;
  r->who[r->n++] = who;
}

static void undo_reread_here(int who) { undo_reread_note(xctx->cur_undo_ptr, who); }

/* ISSUE 2453 -- A TAB WITH NO UNSAVED EDIT SHOWS WHAT ANOTHER TAB SAVED. Two tabs on one bench: the
 * Hierarchy window's `Upd`, or a save, in one of them, and the other went on showing the sheet it
 * had read; at its first event it got a `*` for a change nobody had made there, an edit then went
 * onto the older sheet, and the save could only ask which of the two to lose.
 * Now such a tab reads its file again by itself, at the first event a hand brings it (callback())
 * or right after a click on its tab (`xschem backup take_saved`). Only when nothing can be lost or
 * pulled from under a hand: the sheet has no unsaved edit, nothing is selected, in hand or under way, no
 * form or window that holds an object of the sheet by its number is up (sheet_take_saved_may,
 * xschem.tcl; a script and a --pipe session are as before). Else it waits for the next event, still
 * told, so that a save asks.
 * ONLY WHAT THAT TAB WROTE IS TAKEN: a file with anything else in it (sch_told_size[], sch_told_sum[]:
 * a merge that left its marks, a file still being written, another program's) is another program's
 * change. It is not read: the sheet gets its `*` as for any such change, and the save asks.
 * The level, the view, the read-only mode and the highlights stay. The undo list stays too, with the sheet as
 * it was as one more step; a step from before this read is older than the file, so `u` back to it
 * makes the tab a told one again (undo_reread_popped()) and its save asks, also after saves of its own.
 * The session log holds the read as `xschem backup take_saved now`, so that a log given again shows
 * the same sheet (`now`: not asked whether a hand is there); where no other tab saved it does nothing.
 * Answers 1 read again, -1 waiting, 0 nothing to do. `busy`: the count of the event under way. */
int sheet_take_saved(int busy, int now)
{
  int l = xctx->currsch, logged;
  char name[PATH_MAX];
  struct stat sb;
  unsigned int sum[2];

  if(l < 0 || l >= CADMAXHIER || !(xctx->sch_saved_elsewhere[l] & 1) || !xctx->sch_told_size[l] ||
     xctx->modified || (!has_x && !now)) return 0;
  if(!xctx->sch[l] || !xctx->sch[l][0] || strstr(xctx->sch[l], ".xschem_embedded_") ||
     undo_reread_above()) return 0;
  tcleval(now ? "set _x_ 1" : "if {[info procs sheet_take_saved_may] ne {}} {sheet_take_saved_may} else {set _x_ 0}");
  if(!strcmp(tclresult(), "0")) return 0;
  if(strcmp(tclresult(), "1") || xctx->semaphore > busy || xctx->ui_state || xctx->lastsel) return -1;
  my_strncpy(name, xctx->sch[l], S(name));
  if(stat(name, &sb) || !S_ISREG(sb.st_mode)) return 0;
  if(sheet_note_valid(l) && !sheet_file_changed()) {
    xctx->sch_saved_elsewhere[l] = 0; /* the other tab saved the very sheet this one shows */
    return 0;
  }
  if(sb.st_size != xctx->sch_told_size[l] || !sheet_file_sum(name, sum) ||
     sum[0] != xctx->sch_told_sum[l][0] || sum[1] != xctx->sch_told_sum[l][1]) {
    xctx->sch_told_size[l] = 0; /* not what the tab saved: not looked at again at every event */
    return 0;
  }
  xctx->push_undo();
  move_back_drop();
  remove_symbols();
  load_schematic(1, name, 0, 0); /* the undo list, the mode and the title stay; notes the read (undo_reread_here()) */
  xctx->prep_hash_inst = xctx->prep_hash_wires = xctx->prep_net_structs = xctx->prep_hi_structs = 0;
  if(xctx->hilight_nets) propagate_hilights(1, 1, XINSERT_NOREPLACE);
  draw();
  logged = actionlog_cmd_logged; /* the line of the door under way is still to come */
  if(!now) log_action_noecho("xschem backup take_saved now");
  actionlog_cmd_logged = logged;
  tcl_call("sheet_take_saved_say", name, NULL, NULL);
  return 1;
}

/* `xschem reload keep_undo`, the reload of the box's `Reload from disk`: File > Reload's, but the undo
 * list stays, with the sheet and its unsaved edits as one more step: `u` brings them back, and the save
 * of that sheet asks, as after the read above. Answers 1 when the step was kept. */
static int load_keeps_undo = 0;
int sheet_reload_keep_undo(void)
{
  int l = xctx->currsch, before = xctx->cur_undo_ptr, who, ret;

  who = (l >= 0 && l < CADMAXHIER && (xctx->sch_saved_elsewhere[l] & 3)) ? 2 : 4;
  xctx->push_undo();
  remove_symbols();
  load_keeps_undo = 1;
  ret = load_schematic(1, xctx->sch[l], 1, 1);
  load_keeps_undo = 0;
  if(xctx->cur_undo_ptr != before) undo_reread_here(who);
  return ret;
}

/* a step is pushed on top of a sheet from before the read: the steps from here on grow from it,
 * and every one of them is without that change until a save (a place no step reaches) */
void undo_reread_pushed(void)
{
  int who = undo_reread_above();
  if(who) undo_reread_note(INT_MAX, who);
}

void undo_reread_popped(int redo)
{
  if(!xctx->undo_reread.n || redo == 2 || xctx->currsch < 0 || xctx->currsch >= CADMAXHIER ||
     xctx->undo_level != xctx->currsch) return;
  xctx->sch_saved_elsewhere[xctx->currsch] = (xctx->sch_saved_elsewhere[xctx->currsch] & 1) | undo_reread_above();
}

static void save_tell_other_tabs(const char *schname)
{
  Xschem_ctx **ctxs = get_save_xctx();
  Xschem_ctx *c;
  int w, i, l = xctx->currsch, known;

  if(l >= 0 && l < CADMAXHIER) xctx->sch_saved_elsewhere[l] = 0;
  /* issue 2453: a sheet from before a read is what the file holds now: that read goes. The others
   * stay: `u` past this save and past the read brings a sheet older than the other tab's save */
  if(xctx->undo_level == l) undo_reread_note(0, 0);
  known = l >= 0 && l < CADMAXHIER && xctx->sch_seen_name[l] == sheet_name_hash(schname); /* sheet_file_note(), just now */
  for(w = 0; w < MAX_NEW_WINDOWS; ++w) {
    c = ctxs[w];
    if(!c || c == xctx) continue;
    for(i = 0; i <= c->currsch && i < CADMAXHIER; ++i) {
      if(c->sch[i] && backup_same_file(schname, c->sch[i])) {
        c->sch_saved_elsewhere[i] |= 1; /* (a redo takes bit 2 off, not this one) */
        c->sch_told_size[i] = known ? xctx->sch_seen_st[l].st_size : 0; /* issue 2453: what was written */
        if(known) memcpy(c->sch_told_sum[i], xctx->sch_seen_sum[l], sizeof(c->sch_told_sum[i]));
      }
    }
  }
}

int save_schematic(const char *schname, int fast) /* 20171020 added return value */
{
  FILE *fd;
  struct stat buf;
  xRect *rect;
  int rects;
  char msg[PATH_MAX + 100];
  Beside_write bw;      /* the write beside the file and its putting in place (beside_open()) */
  char *oldname = NULL;  /* issue 1975: the name the window had, when this save changes it */
  int renamed = 0, exists, ok = 1;
  int swapped = 0;       /* issue 2036: the name is not the file that was written */
  int over = 0;          /* issue 2096: the question about another tab's save was answered Yes:
                          * one note is said after the write (save_over_other_tab_say) */
  Save_backup_look bklook; /* issue 2300: the autosave file beside the cell, before the write */
  int run_here = 0;      /* issue 2308: simulate_run_here() before this save changed the name */
  char pkey[40]; const char *pv; /* issue 2377: the note of a press, kept by this window's number */
  int press_here = 0;    /* issue 2377: that note names the sheet this window shows, before the name changes */

  save_did_fail = 0;
  if(!schname || !strcmp(schname, "")) return 0;

  dbg(1, "save_schematic(): currsch=%d schname=%s\n",xctx->currsch, schname);
  dbg(1, "save_schematic(): sch[currsch]=%s\n", xctx->sch[xctx->currsch] ? xctx->sch[xctx->currsch] : "<NULL>");

  if(!xctx->sch[xctx->currsch]) { /* no current schematic name -> assign new name */
    my_strdup2(_ALLOC_ID_, &xctx->sch[xctx->currsch], schname);
    set_modify(-1); /* set title to new filename */
  }
  else if(strcmp(schname, xctx->sch[xctx->currsch])) { /* user asks to save to a different filename */
    /* issue 1975: the name is needed by the write (write_xschem_file() reads it), the title
     * waits for the file; `oldname` comes back on every failure below */
    run_here = simulate_run_here(); /* issue 2308: asked while the window has the name of the press */
    my_snprintf(pkey, S(pkey), "%d,sheet", xctx->window_number);
    pv = Tcl_GetVar2(interp, "simulate_callback_note", pkey, TCL_GLOBAL_ONLY);
    press_here = pv && xctx->sch[0] && !strcmp(pv, xctx->sch[0]);
    my_strdup2(_ALLOC_ID_, &oldname, xctx->sch[xctx->currsch]);
    my_strdup2(_ALLOC_ID_, &xctx->sch[xctx->currsch], schname);
    renamed = 1;
  }
  else { /* user asks to save to same filename */
    if(!stat(xctx->sch[xctx->currsch], &buf)) {
      int asked = 0; /* issue 2096: ONE question per save */
      /* issue 2096: another tab of this xschem has saved the file since this tab read it. THAT
       * is asked, whatever the file's time says, before anything is written (a hand's two
       * saves lie seconds apart, and the box below does not say who changed the file). An
       * answer given after another window came in front is no Yes for this one. `unasked`: not
       * a hand (a script, a session started with --pipe): the test below holds. */
      int told = (xctx->currsch >= 0 && xctx->currsch < CADMAXHIER) ? xctx->sch_saved_elsewhere[xctx->currsch] : 0;
      save_over_done = 0;
      if(save_over_on) {
        if(told || sheet_file_changed()) save_over_done = 1;
        asked = 1;
      }
      if(!asked && has_x && (told & 3)) {
        Xschem_ctx *asked_in = xctx;
        tclsetvar("save_unwritable_file", schname);
        tcleval("if {[info procs save_saved_elsewhere_ask] ne {}} "
                "{save_saved_elsewhere_ask $save_unwritable_file} else {set _x_ unasked}");
        if(strcmp(tclresult(), "unasked")) {
          asked = 1;
          if(strcmp(tclresult(), "yes") || xctx != asked_in) {
            save_was_declined = !strcmp(tclresult(), "reloaded") ? 2 : 1; /* issue 2453 */
            save_did_fail = 3; /* the door that asked stops, as for a save that failed (save()) */
            if(xctx == asked_in) backup_after_declined_save(); /* issue 2098 */
            return 0;
          }
          over = 1;
          save_over_done = 1;
        }
      }
      /* the file changed and no tab or window of this session is known to have saved it
       * (another program, another xschem), or it is a script that saves. Issue 2096: Escape answers No in this box
       * (ask_save, xschem.tcl), and its No stops the door that asked, as the No above does:
       * File > Clear Schematic and File > Open went on, and the edit was in no file */
      if(!asked && (sheet_file_changed() || (told & 6) || (told && !sheet_note_valid(xctx->currsch)))) {
        /* issue 2453: the box is Tcl's (save_file_changed_ask, xschem.tcl): Save anyway, Reload
         * from disk or Cancel. `unasked`: a script, a session started with --pipe or with no
         * display. It is never held by a box: nothing is written, one line says so and the save
         * answers 0 (with no display it did, after an error of Tcl's about the box). So is a
         * script's save over another TAB's save, at any pace, and of a sheet that `u` brought
         * back from before the read of one: `told`, which the file's time does not show. A tab
         * that saved the very sheet this one had read changed nothing. */
        Xschem_ctx *asked_in = xctx; /* issue 2098 */
        tcl_call("save_file_changed_ask", schname, (told & 3) ? "1" : "0", NULL);
        if(strcmp(tclresult(), "yes") || xctx != asked_in) {
          save_was_declined = !strcmp(tclresult(), "reloaded") ? 2 : 1;
          save_did_fail = 4;
          if(xctx == asked_in) backup_after_declined_save(); /* issue 2098 */
          return 0;
        }
        save_over_done = 1;
      }
    }
  }
  exists = !stat(schname, &buf);
  /* issue 1974: the question before a sheet with nothing on it goes over a design */
  if(exists && has_x && sheet_is_empty() && file_holds_objects(schname)) {
    tclsetvar("save_unwritable_file", schname);
    tcleval("if {[info procs save_empty_over_design_ask] ne {}} "
            "{save_empty_over_design_ask $save_unwritable_file} else {set _x_ yes}");
    if(strcmp(tclresult(), "yes")) {
      if(renamed) {
        my_strdup2(_ALLOC_ID_, &xctx->sch[xctx->currsch], oldname);
        my_free(_ALLOC_ID_, &oldname);
      }
      /* issue 1974: No here means the save that was asked for did not happen. A door that
       * asked "save?" and was answered Yes stops, as for a save that failed (save(),
       * actions.c): File > New no longer goes on to an untitled sheet in which the box's
       * "press u" would bring the design back */
      save_did_fail = 2;
      return 0;
    }
  }
  /* issue 2300: whose autosave file stands beside the cell, asked before the cell is written
   * (save_backup_look(), above); acted on after the write that worked (save_backup_done()) */
  save_backup_look(schname, renamed, &bklook);
  if(!(fd = beside_open(schname, &bw)))
  {
    fprintf(errfp, "save_schematic(): problems opening file %s \n",schname);
    if(renamed) { /* issue 1975: the window keeps its old name */
      my_strdup2(_ALLOC_ID_, &xctx->sch[xctx->currsch], oldname);
      my_free(_ALLOC_ID_, &oldname);
    }
    save_did_fail = 1;
    /* a disk with no room for one more name: the alert of a failed write, and the saved file
     * is as it was; else issue 1960's: which file, and the way out (File > Save as) */
    if(bw.refused == 2) save_write_failed_alert(schname, 0, bw.exists, bw.err);
    else save_failed_alert(schname);
    return 0;
  }
  unselect_all(1);
  rects = xctx->rects[PINLAYER];
  rect = xctx->rect[PINLAYER];
  sort_symbol_pins(rect, rects, schname);
  /* This is the persistent .sch artifact: coalesce split wire segments to the byte-stable form
   * (W4 / D1). Undo snapshots and autosave backups deliberately do NOT set this. */
  coalesce_wires_on_save = 1;
  write_xschem_file(fd);
  coalesce_wires_on_save = 0;
  /* issue 1974: the write is checked */
  if(ferror(fd)) ok = 0;
  if(fflush(fd)) ok = 0;
  beside_last_bits(fd, &bw); /* issue 1990 */
  if(fclose(fd)) ok = 0;
  bw.look = 1; /* issue 2219: the made file stays open until the look below is done */
  ok = beside_close(schname, &bw, ok);
  /* issue 2036: one more look at the name, now that the file is in place */
  if(ok && !save_name_holds_it(schname, &bw)) { ok = 0; swapped = 1; }
  part_id_done(&bw.id); /* issue 2219: on every road, right after the look */
  if(!ok) {
    if(swapped) dbg(0, "save_schematic(): %s is not the file that was written\n", schname);
    else dbg(0, "save_schematic(): the write of %s failed%s\n", schname,
        bw.cut ? "" : "; the saved file is as it was");
    /* issue 1974: a write in place that failed has changed the file's time, and it was this
     * window that changed it: the next File > Save is not asked whether the file "has been
     * changed since opening" (not for a Save as: that time is the old name's) */
    if(bw.cut && !renamed && !stat(schname, &buf)) xctx->time_last_modify = buf.st_mtime;
    if(renamed) { /* issue 1975: the window keeps its old name */
      my_strdup2(_ALLOC_ID_, &xctx->sch[xctx->currsch], oldname);
      my_free(_ALLOC_ID_, &oldname);
    }
    /* issue 1974: a NEW name that was written in place and cut (a name too long for a part
     * name, on a full disk) is not left under that name: no file is made, and the alert says
     * so, as make_schematic() and create_sch_from_sym() do */
    if(bw.cut && !bw.exists) unlink_made(schname);
    save_did_fail = 1;
    if(swapped) save_not_in_place_alert(schname); /* issue 2036 */
    else save_write_failed_alert(schname, bw.cut && bw.exists, bw.exists, 0);
    return 0;
  }
  if(renamed) {
    /* ISSUE 1991: A SAVE AS THAT WORKED REMOVES THE AUTOSAVE FILE OF THE OLD PLACE, WHEN IT IS
     * THIS WINDOW'S OWN. The sheet is saved under the new name and that file holds nothing
     * unsaved any more; it stayed beside the old cell, and the next opening of the old cell
     * offered an edit that was already saved elsewhere. By issue 1980's rule and with its test
     * (remove_backup_file_if_owned()): only a file this window wrote, that no other window or
     * tab relies on, and that nothing has replaced since. A Save as that failed does not come
     * here: everything is kept (issue 1975). */
    char oldbak[PATH_MAX];
    if(!strstr(oldname, ".xschem_embedded_") && backup_file_name(oldbak, S(oldbak), oldname))
      remove_backup_file_if_owned(oldbak);
    my_free(_ALLOC_ID_, &oldname);
    /* issue 2308: A Save as THAT WORKED KEEPS THE RUN OF THIS WINDOW'S Simulate BUTTON. The note
     * of the press (tctx::<window>_simulate_sheet) named the sheet the window showed at its top
     * level, and this save has given that sheet another name: simulate_run_here() answered 0
     * from here on, the lines at the end of this function took the mark off and forgot the
     * id, Ctrl-w and Quit asked nothing about the run, and the next press of Simulate started
     * a second simulator beside the live one. Where the run was this window's before the name
     * changed (run_here: the same test, so a simulator in a terminal window and a window that
     * showed another sheet than at the press are as they were) the note follows the name. A
     * Save as that failed does not come here: the window has its old name again and the note
     * still names it, so everything is as it was. Row S2308-M7 of
     * tests/headless/test_ctrl_w_asks_while_simulate_runs_2308.tcl. */
    if(run_here) {
      char note[256];
      my_snprintf(note, S(note), "tctx::%s_simulate_sheet", xctx->current_win_path);
      if(Tcl_GetVar(interp, note, TCL_GLOBAL_ONLY))
        Tcl_SetVar(interp, note, xctx->sch[0] ? xctx->sch[0] : "", TCL_GLOBAL_ONLY);
    }
    /* issue 2377: the note kept by the window's NUMBER (simulate, xschem.tcl) follows the name too */
    if(press_here) Tcl_SetVar2(interp, "simulate_callback_note", pkey, xctx->sch[0] ? xctx->sch[0] : "", TCL_GLOBAL_ONLY);
    set_modify(-1); /* set title to new filename */
  }
  /* update time stamp */
  if(!stat(schname, &buf)) {
    xctx->time_last_modify =  buf.st_mtime;
  }
  sheet_file_note(schname); /* issue 2453 */
  save_tell_other_tabs(schname); /* issue 2096: the file is this tab's sheet now, and nobody else's */
  if(over) {
    /* issue 2096: ONE NOTE AT THE Yes OF THE QUESTION ABOUT ANOTHER TAB'S SAVE, after the write
     * that worked: the Command window (save_over_other_tab_say, xschem.tcl) and, as a comment,
     * the session log. The tab whose save was written over is NOT marked: a mark made Quit ask
     * about it, its Yes brought the question, and that Yes marked the first tab again, look
     * after look. No box, nothing brought in front. The log's line is written without its
     * mirror in the Command window and without telling the door's wrapper that the door has
     * logged itself (the door's own line is still to come). */
    int logged = actionlog_cmd_logged;
    const char *said;
    Tcl_Obj *res = Tcl_GetObjResult(interp);
    Tcl_IncrRefCount(res);
    tclsetvar("save_unwritable_file", schname);
    tclsetvar("save_over_other_tab_said", "");
    tcleval("if {[info procs save_over_other_tab_say] ne {}} {catch {save_over_other_tab_say $save_unwritable_file}}");
    said = tclgetvar("save_over_other_tab_said");
    if(said && said[0]) log_action_noecho("# %s", said);
    actionlog_cmd_logged = logged;
    Tcl_SetObjResult(interp, res);
    Tcl_DecrRefCount(res);
  }
  my_strncpy(xctx->current_name, rel_sym_path(schname), S(xctx->current_name));
  my_strncpy(xctx->current_dirname, tcl_call("get_directory", schname, NULL, NULL),
             S(xctx->current_dirname));
  /* why clear all these? */
  /*
   * xctx->prep_hi_structs=0;
   * xctx->prep_net_structs=0;
   * xctx->prep_hash_inst=0;
   * xctx->prep_hash_wires=0;
   */
  if(!strstr(xctx->sch[xctx->currsch], ".xschem_embedded_")) {
    if(fast) set_modify(2); /* only clear modified flag, no title/tab/sim buttons update */
    else     set_modify(0);
    /* a real save committed the edits: drop the cellName~.sch. Issue 2300: not unseen a file
     * this window did not write and was never asked about (save_backup_done()) */
    save_backup_done(&bklook);
    /* issue 1716: the unselect_all() above orphans a live fluid drag, and its committed geometry is
     * now in the file: nothing is left for fluid_reroute_orphan_check() (move.c) to declare */
    if(xctx->fluid_reroute_active && !(xctx->ui_state & STARTMOVE)) xctx->fluid_reroute_settled = 1;
  }
  /* A save takes the mark of the window's last simulation off: what it showed was simulated
   * before this save. Issue 2308: NOT WHILE A RUN OF THIS WINDOW'S Simulate BUTTON IS UNDER WAY
   * IN THE BACKGROUND (simulate_run_here(), actions.c: a run the doors ask about). The three
   * lines below made the button plain and forgot
   * the run's id: the next press of Simulate started a second simulator, and the first,
   * still at work, was no window's run any more, so Ctrl-w and Quit asked nothing about it
   * (simulate_runs_under_way, xschem.tcl). The mark, the variable and the id of a run under
   * way are left as they are; the run's end takes them. For a simulator in a terminal window
   * the three lines run as they always did: the next press opens a new terminal. Rows
   * S2308-M4, S2308-M5 and S2308-M7 of
   * tests/headless/test_ctrl_w_asks_while_simulate_runs_2308.tcl. */
  if(!simulate_run_here()) {
    tclvareval("catch {", xctx->top_path, ".menubar entryconfigure Simulate -background $simulate_bg}", NULL);
    tclvareval("set tctx::", xctx->current_win_path, "_simulate $simulate_bg", NULL);
    tclvareval("catch {unset tctx::", xctx->current_win_path, "_simulate_id}", NULL);
  }
  /* set local simulation directory if local_netlist_dir is set*/
  set_netlist_dir(2, NULL);
  return 1;
}

/* from == -1: link symbols to all instances, from 0 to instances-1
 * from >=  0: link symbols from pasted schematic / clipboard */
void link_symbols_to_instances(int from)
{
  int cond, i, merge = 1;
  char *type=NULL;
  char *name = NULL;

  if(from < 0 ) {
    from = 0;
    merge = 0;
  }
  for(i = from; i < xctx->instances; ++i) {
    dbg(2, "link_symbols_to_instances(): inst=%d\n", i);
    dbg(2, "link_symbols_to_instances(): matching inst %d name=%s \n",i, xctx->inst[i].name);
    dbg(2, "link_symbols_to_instances(): -------\n");
    my_strdup2(_ALLOC_ID_, &name, tcl_hook2(translate(i, xctx->inst[i].name)));
    xctx->inst[i].ptr = match_symbol(name);
    my_free(_ALLOC_ID_, &name);
  }
  for(i = from; i < xctx->instances; ++i) {
    type=xctx->sym[xctx->inst[i].ptr].type;
    cond= type && IS_LABEL_SH_OR_PIN(type);
    if(cond) {
      xctx->inst[i].flags |= PIN_OR_LABEL; /* label or pin */
      my_strdup2(_ALLOC_ID_, &xctx->inst[i].lab, get_tok_value(xctx->inst[i].prop_ptr,"lab",0));
    }
    else xctx->inst[i].flags &= ~PIN_OR_LABEL; /* ordinary symbol */
  }
  /* symbol_bbox() might call translate() that might call prepare_netlist_structs() that
   * needs .lab field set above, so this must be done last */
  for(i = from; i < xctx->instances; ++i) {
    symbol_bbox(i, &xctx->inst[i].x1, &xctx->inst[i].y1, &xctx->inst[i].x2, &xctx->inst[i].y2);
    if(merge) select_element(i,SELECTED,1, 0); /* leave elements selected if a paste/copy from windows is done */
  }
}

/* Issue 2151: THE SHEET'S SYMBOLS ARE READ AGAIN BEFORE A NETLIST STARTS, those whose file is
 * another one than the one that was read, EACH INTO THE PLACE IT HAS IN THE SHEET'S LIST.
 * A sheet holds a copy of every symbol it places, read when the sheet was read. The SPICE,
 * Spectre and tEDAx drivers write the sheet's own lines from those copies, and only then drop
 * the copies and read the files (remove_symbols() and pop_undo(2, 0), to be rid of symbols no
 * longer placed before the walk down); the definitions below are written from the files. So a
 * symbol saved from another tab, another xschem or an editor reached the instance lines one
 * netlist after it reached the definitions, a netlist of one level (which never drops the
 * copies) never took it, and with the undo kept in memory (whose pop gives the copies back,
 * not the files) no netlist took it. Now the doors of a netlist (the `netlist` arm of
 * scheduler.c: the key, the menu, the command, ASE-L; the key of a netlist of this level,
 * callback.c) call netlist_reread_changed_symbols() before the driver: a symbol whose file is
 * no longer the one load_sym_def() noted (xSymbol.file_path, file_st, file_nsec: device,
 * inode, size, time and mode, as issue 1980 notes an autosave file) is read again, the others
 * stay as they are, and a netlist with no such file costs one stat() per symbol (the path is
 * kept, not asked again: abs_sym_path() is a Tcl call for each).
 * THE PLACE IS KEPT. The drivers write ONE definition for a cell name, from the first symbol of
 * the list that has the name, and none when that one is a primitive of the format: so the
 * list's order is part of the netlist. A symbol read again is therefore read at the list's end
 * (load_sym_def() appends one record), and only when it is in hand is it put where the old one
 * stood and the old one freed from the end: no other entry moves, no instance's link
 * (xInstance.ptr) is written, the names of the list in order are the same before and after.
 * The instances of that symbol get what link_symbols_to_instances() gives every instance:
 * their nodes freed while the old pins still say how many there are, the label mark and the
 * box worked out again.
 * WHAT load_sym_def() READS OF THE LIST, AND THE TWO STEPS THAT FOLLOW FROM IT. For a sheet
 * placed as a symbol (sch_placed_as_symbol(): the test align_sch_pins_with_sym() makes)
 * load_sym_def() asks get_sym_type() twice: for the pins of the cell's `.sym`, whose ORDER the
 * sheet's pins take, and for the type of every symbol the sheet places (a `.sym` FILE that places
 * symbols is asked the same). get_sym_type() answers from the list when it has a symbol of that
 * name, else from the file. So such a copy HANGS on other symbols (sym_hangs()): on what the list
 * holds when it is read, and on the files get_sym_type() read, which are noted on the copy since
 * issue 2176 (xSymbol.dep; reread_dep_changed() asks them). Therefore:
 *   step 1: every changed symbol that hangs on no other is read again, into its place;
 *   step 2: when step 1 read one, or when a file a hanging copy was made from is another one
 *           (its own, or one noted on it: the `.sym` of a cell placed only as its sheet, a
 *           placed symbol the list does not hold), EVERY hanging copy is read again, into its
 *           place: it then meets the new copies in the list, or the files where the list has
 *           none.
 * All of them, not the changed ones: a hanging copy also took answers from the list, and which
 * of the list's symbols it asked is not noted; reading one more is the same copy again.
 * A FILE THAT CANNOT BE READ KEEPS THE COPY. A file that is gone, is a folder now or cannot be
 * opened leaves the copy in memory as it is. The file that could not be opened is noted on
 * the copy as it was found, so the door does not try it again while it is the same file: it
 * is tried when it is another one (its mode counts).
 * The sheet is not touched: nothing is selected or unselected, no undo step is made, the sheet
 * is not marked changed and nothing is drawn.
 * A symbol whose file was not there when the sheet was read is noted as such (file_nsec -1,
 * no path) and is read, into its place, when a file of its name is there.
 * NOT read again, as before: an embedded symbol (the sheet's own copy is the symbol), a
 * generator, a symbol from the web (no file of its own was looked for: file_path NULL), and
 * every symbol while `keep_symbols` is set (the drivers keep the copies too then). A file of
 * the same name put earlier on the search path is not seen.
 * Where the system gives no fine time and no inode, a file written in place within the second
 * it was read in, with the same size, is not seen as another one.
 * ONE STATE IN WHICH NOTHING IS READ AGAIN: a symbol the netlister made for a `schematic`
 * attribute (base_name; left in the list by a netlist under keep_symbols) is a changed copy
 * of its base. When that base would be read again the made one could only be renewed by
 * dropping the whole list, and that loses a symbol the sheet holds embedded (measured: a file
 * of its name takes its place, in the netlist and in what the sheet would save). So there the
 * copies stay, the netlist is what it was before this issue, and one sentence says so and
 * what to do (netlist_reread_kept_say(); the file it names may be one noted on a hanging copy,
 * the cell's `.sym`: issue 2176). The state is seen with either undo: the copy the
 * undo in memory makes of the list keeps the made symbol's mark (keep_made_symbol_marks(),
 * in_memory_undo.c). It is entered by any netlist that kept its symbols: the option, and
 * `xschem netlist -keep_symbols` (the operating-point annotation's own netlist).
 * Returns how many symbols were read again. */

/* a sheet placed as a symbol: THE test of align_sch_pins_with_sym() (load_sym_def()), which
 * calls this; the name is the symbol's, as the list holds it */
static int sch_placed_as_symbol(const char *name)
{
  const char *ptr;

  return name && (ptr = strrchr(name, '.')) && !strcmp(ptr, ".sch");
}

/* Issue 2176: THE OTHER FILES A SYMBOL'S COPY IS MADE FROM ARE NOTED WITH IT.
 * load_sym_def() asks get_sym_type() for the pins of the cell's `.sym` (a sheet placed as a
 * symbol takes the ORDER of its pins from it) and for the type of every symbol a symbol's file
 * places. get_sym_type() answers from the sheet's list or, when the list has no symbol of that
 * name, from the symbol's FILE. Such a file is no symbol of the list, so issue 2151's note of a
 * symbol's own file did not see it: a cell placed ONLY as its sheet kept the old pin order
 * when the cell's `.sym` was saved elsewhere (undo on disk: the first whole netlist had the
 * instance line in the old order against the definition in the new one).
 * While load_sym_def() loads a symbol, get_sym_type() notes here each file it looks at, once
 * for a name: the file it opened; a file that is there and cannot be opened; or that no file
 * of the name was there. load_sym_def() hands the notes to the symbol's record (xSymbol.dep,
 * deps), with the mark that get_sym_type() was asked at all (xSymbol.hangs: the copy hangs on
 * the sheet's list as well). netlist_reread_changed_symbols() reads both. The notes of an
 * enclosing load are kept aside and given back (load_sym_def() counts its own recursion). */
static Sym_dep *dep_collect = NULL; /* the notes of the symbol being loaded */
static int dep_collect_n = 0;
static int dep_collect_on = 0;      /* 1: load_sym_def() is loading a symbol */
static int dep_collect_asked = 0;   /* 1: get_sym_type() was asked while it did */

/* get_sym_type() looked at `path` for the symbol `symname` (fd: the open file, or NULL) */
static void sym_dep_note(const char *symname, const char *path, FILE *fd)
{
  int i, there;
  Sym_dep *d;
  struct stat st;

  for(i = 0; i < dep_collect_n; ++i) if(!strcmp(dep_collect[i].name, symname)) return;
#ifdef __unix__
  there = fd ? !fstat(fileno(fd), &st) : (!stat(path, &st) && S_ISREG(st.st_mode));
#else
  there = !stat(path, &st) && S_ISREG(st.st_mode);
#endif
  my_realloc(_ALLOC_ID_, &dep_collect, (dep_collect_n + 1) * sizeof(Sym_dep));
  d = &dep_collect[dep_collect_n++];
  d->name = NULL;
  d->path = NULL;
  my_strdup2(_ALLOC_ID_, &d->name, symname);
  if(there) {
    my_strdup2(_ALLOC_ID_, &d->path, path);
    d->st = st;
    d->nsec = backup_stat_nsec(&st);
  } else {
    memset(&d->st, 0, sizeof(d->st));
    d->nsec = -1; /* no file of that name was there */
  }
}

/* the notes of a symbol's record are freed (remove_symbol(), free_undo_symbols()) */
void sym_deps_free(xSymbol *sym)
{
  int i;

  for(i = 0; i < sym->deps; ++i) {
    my_free(_ALLOC_ID_, &sym->dep[i].name);
    my_free(_ALLOC_ID_, &sym->dep[i].path);
  }
  my_free(_ALLOC_ID_, &sym->dep);
  sym->deps = 0;
}

/* a copy of a symbol is of the files its original was made from (copy_symbol()); dest's
 * fields are written, not freed: it may be a record that was never filled */
void sym_deps_copy(xSymbol *dest, const xSymbol *src)
{
  int i;

  dest->dep = NULL;
  dest->deps = 0;
  dest->hangs = src->hangs;
  if(src->deps <= 0 || !src->dep) return;
  dest->dep = my_calloc(_ALLOC_ID_, src->deps, sizeof(Sym_dep));
  for(i = 0; i < src->deps; ++i) {
    dest->dep[i] = src->dep[i];
    dest->dep[i].name = NULL;
    dest->dep[i].path = NULL;
    my_strdup2(_ALLOC_ID_, &dest->dep[i].name, src->dep[i].name);
    my_strdup(_ALLOC_ID_, &dest->dep[i].path, src->dep[i].path);
  }
  dest->deps = src->deps;
}

/* issue 2176: the copy at place j hangs on other symbols: load_sym_def() asked get_sym_type()
 * while it made the copy. A sheet placed as a symbol always does (the pins of its cell's
 * `.sym`); a symbol FILE does when it places symbols. Step 2 below reads these. */
static int sym_hangs(int j)
{
  return sch_placed_as_symbol(xctx->sym[j].name) || xctx->sym[j].hangs;
}

/* issue 2176: is one of the OTHER files the copy at place j was made from (xSymbol.dep)
 * another one: saved elsewhere, gone, or there now where none was? Answers the name that was
 * asked for (the cell's `.sym`, a placed symbol), or NULL. A file that is gone, or that is
 * there and cannot be opened, counts as well: the symbol's OWN file can still be read, and a
 * fresh read of it is what a new xschem would hold (load_sym_def() then notes the file as it
 * finds it, so it counts once). The libraries are asked again for every noted name (one Tcl
 * call a note): a file that was not there may be there now, and a file of the same name may
 * stand EARLIER on the search path now than the one that was read (rulings12_F1 R3).
 * *gone is set when the answer is a noted file that is not there any more or cannot be
 * opened (what the one state's sentence says of it). */
static const char *reread_dep_changed(int j, int *gone)
{
  int i;
  xSymbol *sym = &xctx->sym[j];
  Sym_dep *d;
  struct stat buf;
  const char *now;
  FILE *fd;

  for(i = 0; i < sym->deps; ++i) {
    d = &sym->dep[i];
    now = abs_sym_path(d->name, "");
    if(!d->path) {
      if(!stat(now, &buf) && S_ISREG(buf.st_mode)) return d->name;
      continue;
    }
    if(strcmp(now, d->path) && !stat(now, &buf) && S_ISREG(buf.st_mode)) return d->name;
    if(stat(d->path, &buf) || !S_ISREG(buf.st_mode)) {
      *gone = 1;
      return d->name;
    }
    if(buf.st_dev != d->st.st_dev || buf.st_ino != d->st.st_ino ||
       buf.st_size != d->st.st_size || buf.st_mtime != d->st.st_mtime ||
       buf.st_mode != d->st.st_mode || backup_stat_nsec(&buf) != d->nsec) {
      fd = fopen(d->path, fopen_read_mode);
      if(fd) fclose(fd);
      else *gone = 1;
      return d->name;
    }
  }
  return NULL;
}

/* what the file of the symbol at place j is against the note load_sym_def() took.
 * 0: no file to look at (embedded, made by the netlister, no file of its own, gone, a folder);
 * 1: the file that was noted; 2: another one, or a file is there now where none was.
 * For 1 and 2 *path is where the file is and *buf what it is. */
static int reread_file_state(int j, char **path, struct stat *buf)
{
  xSymbol *sym = &xctx->sym[j];

  if((sym->flags & EMBEDDED) || sym->base_name || !sym->name) return 0;
  if(!sym->file_path) {
    /* -1: its file was not there when the sheet was read. Where a file of that name is now
     * is asked again (one Tcl call for each such symbol): a library gives a place only for
     * a file that is there, so the place that was looked at then is not the one */
    if(sym->file_nsec != -1) return 0; /* no file of its own was looked for */
    my_strdup2(_ALLOC_ID_, path, abs_sym_path(sym->name, ""));
    if(stat(*path, buf) || !S_ISREG(buf->st_mode)) return 0;
    return 2;
  }
  my_strdup2(_ALLOC_ID_, path, sym->file_path);
  if(stat(*path, buf) || !S_ISREG(buf->st_mode)) return 0; /* gone, or a folder: the copy stays */
  if(buf->st_dev == sym->file_st.st_dev && buf->st_ino == sym->file_st.st_ino &&
     buf->st_size == sym->file_st.st_size && buf->st_mtime == sym->file_st.st_mtime &&
     buf->st_mode == sym->file_st.st_mode &&
     backup_stat_nsec(buf) == sym->file_nsec) return 1;
  return 2;
}

/* the symbol at place j is read again from its file (path, buf: reread_file_state()) INTO ITS
 * PLACE. 1: it was; 0: the copy stays (the file cannot be read: noted as it was found);
 * -1: the list is not as long as it must be after load_sym_def() (not reached). */
static int reread_symbol_in_place(int j, const char *path, const struct stat *buf)
{
  int i, k;
  int nsym = xctx->symbols; /* the list's length; it is this again when the function returns */
  char *name = NULL;
  FILE *fd;
  xSymbol old;

  /* nothing is dropped before the new one is in hand: can the file be opened at all? */
  fd = my_fopen(path, fopen_read_mode);
  if(fd) {
    fclose(fd);
    /* xctx->sym[] may be moved by the load (check_symbol_storage()): places, not pointers */
    my_strdup2(_ALLOC_ID_, &name, xctx->sym[j].name);
    load_sym_def(name, NULL); /* one record at the list's end, place nsym */
    my_free(_ALLOC_ID_, &name);
    if(xctx->symbols != nsym + 1) return -1;
    if(!xctx->sym[nsym].file_path) {
      remove_symbol(nsym); /* it was not read from a file after all: the last one goes, nothing moves */
      fd = NULL;
    }
  }
  if(!fd) {
    /* there, and it cannot be read: the copy stays, and the file is noted as it was found */
    my_strdup2(_ALLOC_ID_, &xctx->sym[j].file_path, path);
    xctx->sym[j].file_st = *buf;
    xctx->sym[j].file_nsec = backup_stat_nsec(buf);
    return 0;
  }
  dbg(1, "reread_symbol_in_place(): %s, place %d\n", xctx->sym[j].name, j);
  /* the instances' nodes, while the old symbol still says how many pins they were made for */
  for(i = 0; i < xctx->instances; ++i) if(xctx->inst[i].ptr == j) delete_inst_node(i);
  /* the name the instances are linked by stays letter for letter */
  if(strcmp(xctx->sym[nsym].name, xctx->sym[j].name)) {
    my_strdup2(_ALLOC_ID_, &xctx->sym[nsym].name, xctx->sym[j].name);
  }
  /* (the caller reads no base of a made symbol; were one read, its made ones must not keep
   * a pointer into the freed name) */
  for(k = 0; k < nsym; ++k) {
    if(xctx->sym[k].base_name && xctx->sym[k].base_name == xctx->sym[j].name) {
      xctx->sym[k].base_name = xctx->sym[nsym].name;
    }
  }
  old = xctx->sym[j];
  xctx->sym[j] = xctx->sym[nsym];
  xctx->sym[nsym] = old;
  remove_symbol(nsym); /* frees the old one from the end: nothing moves */
  return 1;
}

/* the one state in which nothing is read again (see above): ONE sentence. symname is a symbol
 * whose file IS another one (never the base of the made copy when that one did not change).
 * What to do is said by the undo's kind, because it is another thing: with the undo on disk a
 * whole netlist drops the made copy, and that netlist itself is written half from the
 * sheet's copies and half from the saved files, so the SECOND one is the one to use; with the
 * undo in memory the made copy comes back from the undo at every netlist (with its mark:
 * keep_made_symbol_marks(), in_memory_undo.c), so every netlist is the old one until the
 * sheet is read again.
 * Where it goes: into the Command window's pane when the pane exists (so it is there when the
 * window is opened), and ALSO on stderr when the pane cannot be seen (the window was closed:
 * its corner withdraws it); on stderr when there is no pane, and without a display. It is
 * also left in the Tcl variable netlist_reread_said (what a check reads). The Tcl result
 * under way is kept.
 * gone: the file is one noted on a hanging copy (issue 2176) that is not there any more or
 * cannot be opened: the sentence says that of it, not that it was saved (rulings12_F1 R4). */
static void netlist_reread_kept_say(const char *symname, int gone)
{
  char *msg = NULL;
  Tcl_Obj *saved = Tcl_GetObjResult(interp);

  Tcl_IncrRefCount(saved);
  my_mstrcat(_ALLOC_ID_, &msg, "Symbol ", symname,
    gone ?
    " is gone or cannot be read, and the sheet placed with it is NOT read again for this"
    " netlist: a copy of a symbol made for" :
    " was saved elsewhere and is NOT read again for this netlist: a copy of a symbol made for",
    " a schematic= attribute is still held from a netlist that kept its symbols",
    xctx->undo_type == 1 ?
    ", and with the undo buffer in memory it stays until the sheet is read again"
    " (File > Reload)." :
    gone ?
    ". A whole netlist drops that copy, but that netlist itself can mix the lines of before"
    " with the definitions as they are read now: make the whole netlist a second time and"
    " use the second." :
    ". A whole netlist drops that copy, but that netlist itself can mix the sheet's lines"
    " with the saved definitions: make the whole netlist a second time and use the second.",
    NULL);
  tclsetvar("netlist_reread_said", msg);
  if(has_x) {
    tcleval("if {[info procs ciw_echo] ne {} && [winfo exists .ciw.l.t]} {"
            "ciw_echo $netlist_reread_said note; "
            "if {![winfo viewable .ciw.l.t]} {puts stderr $netlist_reread_said}"
            "} else {puts stderr $netlist_reread_said}");
  } else {
    dbg(0, "%s\n", msg);
  }
  my_free(_ALLOC_ID_, &msg);
  Tcl_SetObjResult(interp, saved);
  Tcl_DecrRefCount(saved);
}

int netlist_reread_changed_symbols(void)
{
  int i, j, k, b, r, n = 0, stop = 0;
  const char *saved = NULL;   /* the name of the first file that is another one (a symbol of the list, */
  const char *dep;            /* or a file a copy of the list was made from: issue 2176) */
  int gone, saved_gone = 0;   /* that file is not there any more, or cannot be opened */
  int sheets = 0, others = 0; /* a copy that hangs on other symbols (sym_hangs()), another symbol: */
                              /* a file it was made from is another one */
  int nsym = xctx->symbols;   /* the list's length; it is this again after every step below */
  struct stat buf;
  char *again;      /* again[j] = 1: the symbol at place j was read again */
  char *state;      /* state[j]: reread_file_state() of the symbol at place j, before anything is read */
  char *path = NULL;
  const char *type;

  if(tclgetboolvar("keep_symbols") || nsym <= 0) return 0;
  again = my_calloc(_ALLOC_ID_, nsym, sizeof(char));
  state = my_calloc(_ALLOC_ID_, nsym, sizeof(char));
  for(j = 0; j < nsym; ++j) {
    state[j] = (char)reread_file_state(j, &path, &buf);
    gone = 0;
    dep = (state[j] && sym_hangs(j)) ? reread_dep_changed(j, &gone) : NULL; /* issue 2176 */
    if(state[j] == 2 || dep) {
      if(!saved) {
        saved = state[j] == 2 ? xctx->sym[j].name : dep;
        saved_gone = state[j] != 2 && gone;
      }
      if(sym_hangs(j)) sheets = 1;
      else others = 1;
    }
  }
  if(sheets || others) {
    /* the one state in which nothing is read: a made symbol whose base would be read again
     * (a base that is a sheet placed as a symbol is read in step 2 whether it changed or not) */
    for(k = 0; k < nsym && !stop; ++k) {
      if(!xctx->sym[k].base_name) continue;
      for(b = 0; b < nsym; ++b) if(xctx->sym[b].name == xctx->sym[k].base_name) break;
      if(b < nsym && (sym_hangs(b) ? state[b] >= 1 : state[b] == 2)) {
        /* the sentence names a file that WAS saved: the first one, not this base, which
         * may be a sheet placed as a symbol whose own file is the noted one */
        netlist_reread_kept_say(saved, saved_gone);
        stop = 1;
      }
    }
    /* step 1: the changed symbols that hang on no other symbol */
    for(j = 0; j < nsym && !stop; ++j) {
      if(state[j] != 2 || sym_hangs(j)) continue;
      if(reread_file_state(j, &path, &buf) != 2) continue;
      r = reread_symbol_in_place(j, path, &buf);
      if(r < 0) stop = 1;
      else if(r) { again[j] = 1; n++; }
    }
    /* step 2: every copy that hangs on other symbols (a sheet placed as a symbol, a symbol
     * file that places symbols), after them (get_sym_type() answers from the list) */
    if(n || sheets) {
      for(j = 0; j < nsym && !stop; ++j) {
        if(!state[j] || !sym_hangs(j)) continue;
        if(!reread_file_state(j, &path, &buf)) continue;
        r = reread_symbol_in_place(j, path, &buf);
        if(r < 0) stop = 1;
        else if(r) { again[j] = 1; n++; }
      }
    }
  }
  if(n) {
    move_back_drop(); /* issue 2428 */
    annot_data_changed(); /* as remove_symbols() tells the annotation */
    /* what link_symbols_to_instances() gives every instance, for those of the symbols read
     * again: the label mark first, the boxes last (symbol_bbox() may ask for the nets) */
    for(i = 0; i < xctx->instances; ++i) {
      if(xctx->inst[i].ptr < 0 || xctx->inst[i].ptr >= nsym || !again[xctx->inst[i].ptr]) continue;
      type = xctx->sym[xctx->inst[i].ptr].type;
      if(type && IS_LABEL_SH_OR_PIN(type)) {
        xctx->inst[i].flags |= PIN_OR_LABEL;
        my_strdup2(_ALLOC_ID_, &xctx->inst[i].lab, get_tok_value(xctx->inst[i].prop_ptr,"lab",0));
      }
      else xctx->inst[i].flags &= ~PIN_OR_LABEL;
    }
    for(i = 0; i < xctx->instances; ++i) {
      if(xctx->inst[i].ptr < 0 || xctx->inst[i].ptr >= nsym || !again[xctx->inst[i].ptr]) continue;
      symbol_bbox(i, &xctx->inst[i].x1, &xctx->inst[i].y1, &xctx->inst[i].x2, &xctx->inst[i].y2);
    }
    xctx->prep_hash_inst = 0; /* a symbol's box may be another one */
    xctx->prep_hi_structs = 0;
    xctx->prep_net_structs = 0;
  }
  my_free(_ALLOC_ID_, &path);
  my_free(_ALLOC_ID_, &again);
  my_free(_ALLOC_ID_, &state);
  return n;
}

/* issue 1817: a replay must see the recorded sheet, not a tidied one (load_sheet_as_is()) */
static int load_as_is = 0;

/* ALWAYS use absolute pathname for fname!!!
 * alert = 0 --> do not show alert if file not existing */
int load_schematic(int load_symbols, const char *fname, int reset_undo, int alert)
{
  FILE *fd;
  char name[PATH_MAX];
  char *ffname = NULL; /*copy of fname so I can change it */
  char msg[PATH_MAX+100];
  struct stat buf;
  int ret = 1; /* success */
  int save_no_autosave = xctx->no_autosave;

  /* Loading is not a user edit: suppress the autosave "~" write so opening a file
   * (and the load-time trim_wires set_modify(1) in cadence mode) never creates or
   * touches a backup. Restored before every return. */
  xctx->no_autosave = 1;
  /* ⚠ xctx->backup_owned is deliberately NOT cleared here (issue 1486, F fix round).
   * It holds the PATH we wrote, not "the current buffer has a backup", so a load
   * cannot make us forget a "~" that is still sitting on disk with our bytes in it.
   * Clearing it here was measured to regress: load foo.sch, edit (foo~.sch written),
   * reload foo.sch -- a reload discards the edit -- then File > New left foo~.sch
   * behind, so the next open offered discarded edits back as crash recovery.
   * Deleting a foreign "~" is prevented by comparing paths, not by forgetting. */

  xctx->prep_hi_structs=0;
  xctx->prep_net_structs=0;
  xctx->prep_hash_inst=0;
  xctx->prep_hash_wires=0;
  my_strdup2(_ALLOC_ID_, &ffname, trim_chars(fname, " \t\n"));
  backup_line_read(ffname); /* issue 2100: the cell read from its own file is not another tab's line */
  if(reset_undo) {
    if(!load_keeps_undo) xctx->clear_undo(); /* issue 2453 */
    /* issue 1716: a new document instance -- an orphaned drag's geometry went with the old one, so
     * fluid_reroute_orphan_check() (move.c) must not declare this one for it (a reload is the same
     * level and file, so only this tells them apart) */
    xctx->fluid_reroute_settled = 1;
    xctx->prev_set_modify = -1; /* will force set_modify(0) to set window title */
    xctx->readonly = 0; /* default editable; raised below if the loaded file is not writable */
    xctx->backup_said_path[0] = '\0'; /* issue 1992: a sheet opened anew is told its cause once more */
  }
  else  xctx->prev_set_modify = 0;           /* will prevent set_modify(0) from setting window title */
  if(ffname && ffname[0]) {
    int generator = 0;
    /* if ffname is a generator add () at end of filename if not already present */
    tcl_call("is_xschem_file", ffname, NULL, NULL);
    if(!strcmp(tclresult(), "GENERATOR")) {
      size_t len = strlen(ffname);
      if( ffname[len - 1] != ')') my_strcat(_ALLOC_ID_, &ffname, "()");
    }
    if(is_generator(ffname)) generator = 1;
    my_strncpy(name, ffname, S(name));
    dbg(1, "load_schematic(): name=%s generator=%d\n", name, generator);
    /* remote web object specified */
    if(is_from_web(ffname) && xschem_web_dirname[0]) {
      /* download into ${XSCHEM_TMP_DIR}/xschem_web */
      tcl_call("download_url", ffname, NULL, NULL);
      /* build local file name of downloaded object */
      my_snprintf(name, S(name), "%s/%s",  xschem_web_dirname, get_cell_w_ext(ffname, 0));
      /* build current_dirname by stripping off last filename from url */
      my_strncpy(xctx->current_dirname, tcl_call("get_directory", ffname, NULL, NULL),
                 S(xctx->current_dirname));
      /* local file name */
      my_strdup2(_ALLOC_ID_, &xctx->sch[xctx->currsch], name);
      /* local relative reference */
      my_strncpy(xctx->current_name, rel_sym_path(name), S(xctx->current_name));
    /* local filename specified but coming (push, pop) from web object ... */
    } else if(is_from_web(xctx->current_dirname) && xschem_web_dirname[0]) {
      /* ... but not local file from web download --> reset current_dirname */
      char sympath[PATH_MAX];
      my_snprintf(sympath, S(sympath), "%s",  xschem_web_dirname);
      /* ffname does not begin with $XSCHEM_TMP_DIR/xschem_web and ffname does not exist */

      if(strstr(ffname, sympath) != ffname /* && stat(ffname, &buf)*/) {
        my_strncpy(xctx->current_dirname, tcl_call("get_directory", ffname, NULL, NULL),
                   S(xctx->current_dirname));
      }
      /* local file name */
      my_strdup2(_ALLOC_ID_, &xctx->sch[xctx->currsch], ffname);
      /* local relative reference */
      my_strncpy(xctx->current_name, rel_sym_path(ffname), S(xctx->current_name));
    } else { /* local file specified and not coming from web url */
      /* build current_dirname by stripping off last filename from url */
      my_strncpy(xctx->current_dirname, tcl_call("get_directory", ffname, NULL, NULL),
                 S(xctx->current_dirname));
      /* local file name */
      my_strdup2(_ALLOC_ID_, &xctx->sch[xctx->currsch], ffname);
      /* local relative reference */
      my_strncpy(xctx->current_name, rel_sym_path(ffname), S(xctx->current_name));
    }

    dbg(1, "load_schematic(): opening file for loading:%s, ffname=%s\n", name, ffname);
    dbg(1, "load_schematic(): sch[currsch]=%s\n", xctx->sch[xctx->currsch]);
    /* issue 1972: a sheet loaded by a hand (File > Open, `xschem load`, `xschem reload`, which
     * bracket this call with text_unworked_hand()) says its texts that cannot be worked out
     * anew; the way down, the way back up and the netlister's walk do not */
    text_unworked_forget(-1);
    if(!name[0]) {
      my_free(_ALLOC_ID_, &ffname);
      xctx->no_autosave = save_no_autosave;
      return 0; /* empty filename */
    }
    /* ISSUE 2301: THE WINDOW NOTES THE TIME OF ITS SHEET'S FILE AT EVERY LOAD, A QUIET ONE TOO.
     * A load that keeps the undo list (reset_undo 0: a quiet walk's way down and up,
     * `xschem go_back 2`, and `xschem load -noundoreset`) left the window with no time of its
     * cell (0), where a hand's load notes it. What reads the time then fell back or fell
     * silent: an earlier session's unsaved work was "older" than a sheet's file that had got
     * a new time on the disk, and the first edit wrote over it with nothing kept
     * (backup_aside_due()). The walks that read other sheets through this window and come
     * back (the netlisters) put the window's own time back themselves (issue 1913).
     * doc/claude/issues/2301-*.md */
    if(!stat(name, &buf)) { /* file exists */
      xctx->time_last_modify =  buf.st_mtime;
    } else {
      /* xctx->time_last_modify = time(NULL); */ /* file does not exist, set mtime to current time */
      xctx->time_last_modify = 0; /* file does not exist, set mtime to 0 (undefined)*/
    }
    /* issue 2096: the sheet of this level is read now; what another tab saved before is in it.
     * The walks that load other sheets do so one level further down (the netlisters) */
    if(xctx->currsch >= 0 && xctx->currsch < CADMAXHIER) {
      /* issue 2453: read with the undo list kept (a clean tab's own read; the walk of the Hierarchy
       * window over a tab that waited to be read): `u` from here leads to a sheet without that save */
      if(!reset_undo && !load_content_from && xctx->sch_saved_elsewhere[xctx->currsch] &&
         xctx->undo_level == xctx->currsch) undo_reread_here((xctx->sch_saved_elsewhere[xctx->currsch] & 3) ? 2 : 4);
      xctx->sch_saved_elsewhere[xctx->currsch] = 0;
    }
    /* issue 2453: what the file is, noted before it is read. Not where the bytes come from another file */
    sheet_file_note(generator || load_content_from ? NULL : name);
    if(generator) {
      char *cmd;
      cmd = get_generator_command(ffname);
      if(cmd) {
        fd = popen(cmd, "r");
        my_free(_ALLOC_ID_, &cmd);
      } else fd = NULL;
    }
    /* issue 1999: the sheet's bytes may come from another file than the one it is named after
     * (level_backup_return(): the bytes this window kept of a level above). Name, folder, mode
     * and time are the cell's; only the read is from that file */
    else fd=my_fopen(load_content_from ? load_content_from : name,fopen_read_mode);
    if( fd == NULL) {
      size_t len;
      ret = 0;
      if(alert) {
        fprintf(errfp, "load_schematic(): unable to open file: %s, ffname=%s\n", name, ffname );
        if(has_x) {
          /* issue 2400: THE WINDOW THIS LOAD IS FOR IS BUSY WHILE ITS NOTICE STANDS. The notice
           * has no grab and the `update` before it reads the events that wait: the pointer over
           * another window's sheet on its way to OK, a key or a click there, made that window
           * the current one, and the lines below cleared ITS drawing and took its unsaved mark
           * off, with no word. A busy window is not left by a crossing (callback.c: a visit
           * that only redraws) nor by a switch (xinit.c: refused), and no new tab or window is
           * made while a notice stands (notice_stand, xschem.tcl; new_schematic(), xinit.c).
           * The mark comes off on that window, whatever is current then (window_wait_mark(),
           * xinit.c). A window that is busy already (a load inside a netlist, inside a key's
           * command) gets no second mark: it is held as long as that other mark lasts.
           * AND THE LOAD GOES ON IN ITS OWN WINDOW ONLY: another one current when the notice has
           * closed, its own is made current again as a walk's is (window_release(), scheduler.c);
           * gone, or not to be made current, nothing more is done and one sentence says so.
           * AND THAT WINDOW IS NOT CLOSED FROM UNDER ITS LOAD: its close button, pressed while
           * the notice stood, took the window away, and the lines below then worked on the
           * window that came in front. The close is refused meanwhile with the sentence of a
           * window that a command will come back to (window_walk_begin(), xinit.c). */
          Xschem_ctx *own = xctx;
          int mark;
          window_walk_begin();
          mark = xctx->semaphore ? 0 : window_wait_mark();
          my_snprintf(msg, S(msg), "Unable to open file: %s", ffname);
          tcl_call("notice_stand", "1", msg, NULL);
          tcleval("update");
          tcl_call("alert_", msg, NULL, NULL);
          tcleval("notice_stand -1");
          window_wait_unmark(mark);
          window_walk_end();
          if(xctx != own && window_ctx_alive(own)) new_schematic("switch", own->current_win_path, "", 1);
          if(xctx != own) {
            if(window_ctx_alive(own)) own->no_autosave = save_no_autosave;
            tcl_call("notice_load_gone", ffname, NULL, NULL);
            my_free(_ALLOC_ID_, &ffname);
            return 0;
          }
        }
      }
      len = strlen(name);
      if(!strcmp(name + len - 4, ".sym")) {
        if(xctx->netlist_type != CAD_SYMBOL_ATTRS) xctx->save_netlist_type = xctx->netlist_type;
        xctx->netlist_type = CAD_SYMBOL_ATTRS;
        set_tcl_netlist_type();
        xctx->loaded_symbol = 1;
      }
      clear_drawing();
      if(reset_undo) set_modify(0);
    } else {
      clear_drawing();
      dbg(1, "load_schematic(): reading file: %s\n", name);
      read_xschem_file(fd);
      if(generator) pclose(fd);
      else fclose(fd); /* 20150326 moved before load symbols */
      /* file-protection fallback: a non-writable file opens read-only */
      if(reset_undo && !generator) xctx->readonly = !file_writable(name);
      if(reset_undo) set_modify(0);
      dbg(2, "load_schematic(): loaded file:wire=%d inst=%d\n",xctx->wires , xctx->instances);
      if(load_symbols) link_symbols_to_instances(-1);
      if(reset_undo) {
        tcl_call("is_xschem_file", xctx->sch[xctx->currsch], NULL, NULL);
        if(!strcmp(tclresult(), "SYMBOL") || xctx->instances == 0) {
          if(xctx->netlist_type != CAD_SYMBOL_ATTRS) xctx->save_netlist_type = xctx->netlist_type;
          xctx->netlist_type = CAD_SYMBOL_ATTRS;
          set_tcl_netlist_type();
          xctx->loaded_symbol = 1;
        } else {
          if(xctx->loaded_symbol) {
            xctx->netlist_type = xctx->save_netlist_type;
            set_tcl_netlist_type();
          }
          xctx->loaded_symbol = 0;
        }
      }
      synth_pin_views(); /* P1 S1: materialize editable pin-name views (symbol-edit only) */
    }
    dbg(1, "load_schematic(): %s, returning\n", xctx->sch[xctx->currsch]);
  } else { /* ffname == NULL or empty */
    /* if(reset_undo) xctx->time_last_modify = time(NULL); */ /* no file given, set mtime to current time */
    if(reset_undo) xctx->time_last_modify = 0; /* no file given, set mtime to 0 (undefined) */
    if(xctx->currsch >= 0 && xctx->currsch < CADMAXHIER) xctx->sch_saved_elsewhere[xctx->currsch] = 0; /* issue 2096 */
    clear_drawing();
    /* Resolve the destination directory FIRST: the untitled namer probes it for a free
     * number, and probing anywhere else than where we are about to write is how issue 0323
     * silently overwrote an occupied untitled.sch. */
    if(getenv("PWD")) {
      /* $env(PWD) better than pwd_dir as it does not dereference symlinks */
      my_strncpy(xctx->current_dirname, getenv("PWD"), S(xctx->current_dirname));
    } else {
      my_strncpy(xctx->current_dirname, pwd_dir, S(xctx->current_dirname));
    }
    /* next free untitled[-n] name, avoiding both files already in that directory and names
     * already open in other windows so a second blank window does not collide (issue 0056) */
    get_unused_untitled_name(xctx->current_dirname, xctx->netlist_type == CAD_SYMBOL_ATTRS,
                             name, S(name));
    my_strncpy(xctx->current_name, name, S(xctx->current_name));
    my_mstrcat(_ALLOC_ID_, &xctx->sch[xctx->currsch],  xctx->current_dirname, "/", name, NULL);
    if(reset_undo) set_modify(0);
  }
  {
    /* Load-time normalization (collapsing degenerate objects, and auto-join/trim
     * of wires when autotrim_wires is set -- e.g. cadence_compat mode) can rewrite
     * geometry and call set_modify(1). That must NOT leave a freshly-opened, user-
     * untouched schematic flagged as modified: it produces a spurious "save?" prompt
     * on the first descend/close. Snapshot the clean state and restore it if the only
     * change came from this normalization. */
    int mod_before_norm = xctx->modified;
    if(!load_as_is) check_collapsing_objects();
    /* Wire-segment maintenance: split each wire at its interior attachment points into
     * independent clickable segments, then trim/merge (pin-aware). Runs inside the
     * mod_before_norm revert so a freshly-opened file is not flagged modified, and under
     * no_autosave. In-memory only: coalesce-on-save (W4, save_wire -> merge_collinear_wires)
     * re-joins these splits on save, so the on-disk .sch stays byte-stable (D1).
     * See doc/claude/specs/wire_segment_splitting.md (W1, W4). */
    if(reset_undo && !load_as_is && tclgetboolvar("autotrim_wires")) maintain_wire_segments();
    if(reset_undo && !mod_before_norm && xctx->modified) set_modify(0);
  }
  update_conn_cues(WIRELAYER, 0, 0);
  if(xctx->hilight_nets && load_symbols) {
    propagate_hilights(1, 1, XINSERT_NOREPLACE);
  }
  /* set local simulation directory if local_netlist_dir is set*/
  if(reset_undo) {
    set_netlist_dir(2, NULL);
    drc_check(-1);
  }
  my_free(_ALLOC_ID_, &ffname);
  if(reset_undo == 1) tcleval("eval_load_file_postprocess");
  xctx->no_autosave = save_no_autosave;
  /* 0688 -- THE DETERMINISTIC SEAM. The annotation mask belongs to the ROOT sheet
   * it was armed for (xctx->annot_root, stamped by annot_show_set in actions.c);
   * when a load has replaced that root, the annotation goes with it. Here rather
   * than only in annot_show_sync_cache() because `xschem get annot_show` must
   * already read 0 the instant this returns -- the ASE-L menu PULL and every
   * scripted reader look before the next bulk bbox evaluation.
   *
   * DESCEND-SAFE BY CONSTRUCTION, not by a special case: descend_schematic()
   * comes through here with currsch > 0 and never moves sch[0], so the
   * comparison cannot fire on it. 0688 section 1 records descend+go_back KEEPING
   * the mask as deliberate. Same-path reloads (Session > Design Window, `xschem
   * reload`, `load -keep_symbols`) keep it for the same reason.
   * go_back() is NOT covered by that argument (issue 1953): it lowers currsch
   * before it loads, and to a root sheet with unsaved edits it comes through here
   * from load_backup_as() with sch[0] set to the root's autosave file. The check
   * knows that file for the length of that load (annot_show_backup_load, actions.c).
   *
   * It reads and writes only the mask, its Tcl mirror and its stamp -- no raw is
   * cleared, re-read or re-attached (the reverted 0683 attempt's data-loss
   * regression, 0683 section 7). */
  annot_show_check_root();
  op_values_loaded(); /* issue 1962: a sheet with no reference gets the sheet as loaded as one */
  if(reset_undo) netlist_notice_down(); /* issue 2455: the notice was the sheet's that is gone */
  return ret;
}

/* issue 1817: load a sheet write_sheet_copy() wrote, for a replay: no split, trim or join, and no
 * dropped zero-length wire, so the wires are the recorded ones in the recorded order */
int load_sheet_as_is(const char *fname)
{
  int ret;
  clear_all_hilights();
  unselect_all(1);
  xctx->currsch = 0;
  remove_symbols();
  load_as_is = 1;
  ret = load_schematic(1, fname, 1, 0);
  load_as_is = 0;
  return ret;
}

void clear_undo(void)
{
  op_values_undo_cleared(); /* issue 1962 */
  undo_park_cleared(); /* issue 2008: a list put aside for this level or one below it is given up */
  xctx->cut_undo_cur = -1; /* issue 2005: the place of a cut's step is not known any more */
  xctx->undo_reread.n = 0; /* issue 2453 */
  xctx->cur_undo_ptr = 0;
  xctx->tail_undo_ptr = 0;
  xctx->head_undo_ptr = 0;
}

static void free_undo_ids_slot(Undo_ids *s);   /* defined below, near push_undo (issue 0043) */

void delete_undo(void)
{
  int i;
  char diff_name[PATH_MAX]; /* overflow safe 20161122 */

  dbg(1, "delete_undo(): undo_initialized = %d\n", xctx->undo_initialized);
  undo_park_drop_all(); /* issue 2008: with the window's undo go the lists put aside for the levels above */
  /* no directory, nothing to delete. undo_initialized and undo_dirname go together since
   * issue 1725 (init_undo()); the name is tested as well so that no path into here can
   * hand a NULL to my_snprintf() again, whatever set the flag. */
  if(!xctx->undo_initialized || !xctx->undo_dirname) {
    /* upstream 0fa7b0ed7: never leak the dir name on the early-return path */
    my_free(_ALLOC_ID_, &xctx->undo_dirname);
    xctx->undo_initialized = 0;
    return;
  }
  clear_undo();
  for(i=0; i<MAX_UNDO; ++i) {
    my_snprintf(diff_name, S(diff_name), "%s/undo%d",xctx->undo_dirname, i);
    xunlink(diff_name);
  }
  rmdir(xctx->undo_dirname);
  my_free(_ALLOC_ID_, &xctx->undo_dirname);
  /* free the disk-undo id side-channel ring (issue 0043) */
  if(xctx->undo_ids) {
    for(i=0; i<MAX_UNDO; ++i) free_undo_ids_slot(&xctx->undo_ids[i]);
    my_free(_ALLOC_ID_, &xctx->undo_ids);
  }
  xctx->undo_initialized = 0;
}

/* Issues 1725 and 1706: the undo directory of this context could not be created.
 *
 * Before, init_undo() set no_undo, left undo_dirname NULL and STILL marked the context
 * initialised. Every later reader of the name then handed NULL to my_snprintf(): delete_undo()
 * when the window was closed or xschem exited, push_undo() once anything cleared no_undo
 * (`xschem set no_undo 0`, which the annotation restore paths issue unconditionally, and
 * undo_shield_push() of every hierarchy walk), and `xschem undo_type memory`.
 *
 * Now the context is never marked initialised without a directory, and instead of losing
 * undo it keeps it IN MEMORY, exactly as `xschem undo_type memory` would have set it:
 *  - with undo merely disabled the hierarchy walks (netlists, hier_psprint) lose their own
 *    save/restore pair (undo_shield_push() in netlist.c says what that costs); the
 *    fall-back keeps that pair working;
 *  - the user keeps undo and redo in that window.
 * What is lost is what memory undo always lacks: nothing to recover after a crash. The user
 * is told once, on stderr and in the status bar, with what to do to get the disk back. The
 * Tcl variable `undo_type` (the Options menu's "Undo buffer on Disk" box, saved per window)
 * follows, so the box tells the truth and ticking it again is the retry. */
static void undo_dir_failed(void)
{
  char msg[PATH_MAX + 300];
  const char *dir = tclgetvar("XSCHEM_TMP_DIR");
  /* Who is on memory undo from now on. With a display the Tcl variable set below is this
   * window's own, and a context made while this window is the current one starts from it
   * (alloc_xschem_data() in xinit.c reads `undo_type`): a window or tab opened from this one
   * is on memory undo as well, whatever its own directory would have done, exactly as after
   * the user's own choice in the Options menu. The message says so. Without a display the
   * variable is left alone and only this context changes. */
  const char *who = has_x ? "this window, and every window or tab opened from it, keeps"
                          : "this window keeps";
  const char *whose = has_x ? "this window, and of every window or tab opened from it,"
                            : "this window";

  if(!dir) dir = "";
  my_free(_ALLOC_ID_, &xctx->undo_dirname);
  xctx->undo_initialized = 0;
  clear_undo(); /* nothing was pushed to disk: the memory stack starts empty */
  xctx->push_undo = mem_push_undo;
  xctx->pop_undo = mem_pop_undo;
  xctx->delete_undo = mem_delete_undo;
  xctx->clear_undo = mem_clear_undo;
  xctx->undo_type = 1; /* memory */
  /* only with a display: there the variable is saved and restored per window (save_ctx,
   * restore_ctx); without one it is a single global that every later context reads */
  if(has_x) tclsetvar("undo_type", "memory");
  dbg(0, "init_undo(): no undo directory could be created in %s (XSCHEM_TMP_DIR): "
         "%s its undo in memory instead, so after a crash there is nothing "
         "of it to recover.\n", dir, who);
  dbg(0, "init_undo(): to have undo on disk again make that directory writable, or point "
         "XSCHEM_TMP_DIR at one that is (set XSCHEM_TMP_DIR <dir>), then tick "
         "Options > Undo buffer on Disk%s (xschem undo_type disk; set undo_type disk).\n",
         has_x ? " in each such window" : "");
  my_snprintf(msg, S(msg), "No undo directory could be created in %s: undo of %s is "
         "kept in memory. Options > Undo buffer on Disk tries the disk again.", dir, whose);
  statusmsg_hold(msg, 1);
  /* The status bar keeps a held line until the next click (statusmsg_hold(), scheduler.c), and
   * the edit that brings this one is usually followed by another click at once: in chained wire
   * drawing the line was on screen for under a second, and the user who looked for it on
   * 2026-11-28 did not see it. The CIW keeps what it is told, so the same sentence goes there
   * too (row E8 of tests/headless/test_undo_dir_fail_1725.tcl). Through a variable: the
   * directory name is data. */
  if(has_x) {
    tclsetvar("ciw_line", msg);
    tcleval("if {[info procs ciw_echo] ne {}} {ciw_echo $ciw_line note}");
  }
}

/* create undo directory in XSCHEM_TEMP_DIR
 * return 1 when this context has (or just got) its directory, 0 otherwise: undo switched
 * off by the caller (no_undo), or the directory could not be made and undo_dir_failed()
 * moved the context to memory undo. */
static int init_undo(void)
{
  if(xctx->undo_initialized && xctx->undo_dirname) return 1;
  if(xctx->no_undo) return 0;
  /* create undo directory */
  if( !my_strdup(_ALLOC_ID_, &xctx->undo_dirname, create_tmpdir("xschem_undo_") )) {
    undo_dir_failed();
    return 0;
  }
  xctx->undo_initialized = 1;
  return 1;
}

/* ---- disk-undo id side-channel (issue 0043) -----------------------------
 * Preserve session-stable object ids across a disk-based undo round-trip. The
 * store funnels re-stamp fresh ids on read_xschem_file, which would break the
 * net-hilight apply-scope overlay and live `xschem object` handles. We snapshot
 * the live ids at push and re-stamp them at pop, positionally (the k-th object
 * written to a slot is the k-th read back). See the Undo_ids doc in xschem.h. */

/* total number of id-bearing gfx objects (rect+line+poly+arc) across all layers */
static int count_gfx_objs(void)
{
  int c, n = 0;
  for(c = 0; c < cadlayers; ++c)
    n += xctx->rects[c] + xctx->lines[c] + xctx->polygons[c] + xctx->arcs[c];
  return n;
}

/* number of NON-synthesized texts (synthesized pin-name views never persist to
 * an undo slot -- save_text skips them, synth_pin_views() regenerates them). */
static int count_user_texts(void)
{
  int i, n = 0;
  for(i = 0; i < xctx->texts; ++i) if(!xctx->text[i].owner_pin_id) ++n;
  return n;
}

/* Walk every gfx object's id in a FIXED type/layer/index order -- the same order
 * at capture and restore, so the k-th visited slot is identical across the disk
 * round-trip. mode 0 = capture (buf[k] = id), mode 1 = restore (id = buf[k]). */
static void walk_gfx_ids(unsigned int *buf, int mode)
{
  int c, i, k = 0;
  for(c = 0; c < cadlayers; ++c) for(i = 0; i < xctx->rects[c]; ++i) {
    if(mode) xctx->rect[c][i].id = buf[k]; else buf[k] = xctx->rect[c][i].id; ++k; }
  for(c = 0; c < cadlayers; ++c) for(i = 0; i < xctx->lines[c]; ++i) {
    if(mode) xctx->line[c][i].id = buf[k]; else buf[k] = xctx->line[c][i].id; ++k; }
  for(c = 0; c < cadlayers; ++c) for(i = 0; i < xctx->polygons[c]; ++i) {
    if(mode) xctx->poly[c][i].id = buf[k]; else buf[k] = xctx->poly[c][i].id; ++k; }
  for(c = 0; c < cadlayers; ++c) for(i = 0; i < xctx->arcs[c]; ++i) {
    if(mode) xctx->arc[c][i].id = buf[k]; else buf[k] = xctx->arc[c][i].id; ++k; }
}

/* Walk NON-synthesized text ids in array order (synth texts are skipped so the
 * sequence matches the save-order; synth views are appended after and excluded). */
static void walk_user_text_ids(unsigned int *buf, int mode)
{
  int i, k = 0;
  for(i = 0; i < xctx->texts; ++i) {
    if(xctx->text[i].owner_pin_id) continue;
    if(mode) xctx->text[i].id = buf[k]; else buf[k] = xctx->text[i].id; ++k;
  }
}

static void free_undo_ids_slot(Undo_ids *s)
{
  my_free(_ALLOC_ID_, &s->wire_id);
  my_free(_ALLOC_ID_, &s->inst_id);
  my_free(_ALLOC_ID_, &s->text_id);
  my_free(_ALLOC_ID_, &s->gfx_id);
  s->n_wire = s->n_inst = s->n_text = s->n_gfx = 0;
  s->valid = 0;
}

/* Snapshot the current live ids into slot *s (called by push_undo, on the same
 * ring index the disk slot uses). */
static void capture_undo_ids(Undo_ids *s)
{
  int i;
  free_undo_ids_slot(s);
  s->n_wire = xctx->wires;
  s->n_inst = xctx->instances;
  s->n_text = count_user_texts();
  s->n_gfx  = count_gfx_objs();
  if(s->n_wire) s->wire_id = my_malloc(_ALLOC_ID_, s->n_wire * sizeof(unsigned int));
  if(s->n_inst) s->inst_id = my_malloc(_ALLOC_ID_, s->n_inst * sizeof(unsigned int));
  if(s->n_text) s->text_id = my_malloc(_ALLOC_ID_, s->n_text * sizeof(unsigned int));
  if(s->n_gfx)  s->gfx_id  = my_malloc(_ALLOC_ID_, s->n_gfx  * sizeof(unsigned int));
  for(i = 0; i < xctx->wires; ++i)     s->wire_id[i] = xctx->wire[i].id;
  for(i = 0; i < xctx->instances; ++i) s->inst_id[i] = xctx->inst[i].id;
  walk_user_text_ids(s->text_id, 0);
  walk_gfx_ids(s->gfx_id, 0);
  s->valid = 1;
}

/* Re-stamp the ids captured in slot *s onto the just-restored objects (called by
 * pop_undo after read_xschem_file, BEFORE synth_pin_views). Bails without touching
 * ids if the restored shape does not match the captured shape -- for a matched
 * push/pop of the same serialized slot it always does; a mismatch means the
 * positional assumption is void, so keep the freshly-stamped ids rather than
 * mis-assign. Restored ids are all <= the current (monotonic) id counters, so
 * future births never collide. */
static void restore_undo_ids(Undo_ids *s)
{
  if(!s || !s->valid) return;   /* nothing captured for this slot: keep fresh ids */
  if(xctx->wires != s->n_wire || xctx->instances != s->n_inst ||
     count_user_texts() != s->n_text || count_gfx_objs() != s->n_gfx) {
    dbg(0, "restore_undo_ids(): slot shape mismatch (w %d/%d i %d/%d t %d/%d g %d/%d), keeping fresh ids\n",
        xctx->wires, s->n_wire, xctx->instances, s->n_inst,
        count_user_texts(), s->n_text, count_gfx_objs(), s->n_gfx);
    return;
  }
  { int i;
    for(i = 0; i < xctx->wires; ++i)     xctx->wire[i].id = s->wire_id[i];
    for(i = 0; i < xctx->instances; ++i) xctx->inst[i].id = s->inst_id[i];
  }
  walk_user_text_ids(s->text_id, 1);
  walk_gfx_ids(s->gfx_id, 1);
}

/* ISSUE 1973: IS THE SNAPSHOT OF THIS SLOT ON THE DISK? A file that is there and holds bytes
 * (gzip writes a header even for an empty sheet, so a file of 0 bytes is a write that failed:
 * a full disk leaves exactly that). Asked by push_undo() after its write and by pop_undo()
 * BEFORE it clears the sheet. */
static int undo_slot_on_disk(int ptr)
{
  char name[PATH_MAX + 40];
  struct stat sb;
  if(!xctx->undo_dirname) return 0;
  my_snprintf(name, S(name), "%s/undo%d", xctx->undo_dirname, ptr % MAX_UNDO);
  return !stat(name, &sb) && S_ISREG(sb.st_mode) && sb.st_size > 0;
}

/* ISSUE 1973: where the sentences about an undo step that is not on the disk go: stderr and the
 * Command window get the whole sentence, the status line (held) the short form, or the whole
 * one when no short form is given. As undo_dir_failed() says its own. The Tcl result of the
 * command under way is kept: an edit's answer must not become this sentence. */
static void undo_say(const char *text, const char *brief)
{
  char msg[PATH_MAX + 500];
  Tcl_Obj *saved = Tcl_GetObjResult(interp);

  Tcl_IncrRefCount(saved);
  dbg(0, "%s\n", text);
  my_strncpy(msg, brief ? brief : text, S(msg));
  statusmsg_hold(msg, 1);
  if(has_x) {
    tclsetvar("ciw_line", text);
    tcleval("if {[info procs ciw_echo] ne {}} {ciw_echo $ciw_line note}");
  }
  Tcl_SetObjResult(interp, saved);
  Tcl_DecrRefCount(saved);
}

/* ISSUE 1973: AN UNDO SNAPSHOT THAT DID NOT REACH THE DISK (a full disk, a quota, a folder
 * that went away: gzip answered an error, or the file is not there or empty). It used to count
 * as taken, and the next reader (a click on a device, a netlist, u) cleared the sheet and read
 * an empty file back: the sheet was gone, with nothing said. Now the window keeps its undo IN
 * MEMORY from here on, as after a folder that could not be made (undo_dir_failed(), issue
 * 1725): the files of the earlier steps are removed (they are behind a step that is missing,
 * and they give their room back), the state this step was to hold is taken in memory, and the
 * user is told ONCE. Nothing reads the disk any more for this window: pop_undo() called by name
 * (the abort of a move, move.c) returns at once on a context with no folder. */
static void undo_write_failed(void)
{
  char msg[PATH_MAX + 400];
  const char *dir = tclgetvar("XSCHEM_TMP_DIR");

  if(!dir) dir = "";
  delete_undo(); /* the files, the folder, the ids, the pointers */
  xctx->push_undo = mem_push_undo;
  xctx->pop_undo = mem_pop_undo;
  xctx->delete_undo = mem_delete_undo;
  xctx->clear_undo = mem_clear_undo;
  xctx->undo_type = 1; /* memory */
  if(has_x) tclsetvar("undo_type", "memory");
  my_snprintf(msg, S(msg), "An undo step could not be written in %s (disk full?). The sheet "
         "is as it is. From now on undo is kept in memory in this window%s. Steps before this "
         "one cannot be undone. Free some space, then Options > Undo buffer on Disk goes back "
         "to the disk, with a new undo list.", dir,
         has_x ? ", and in every window or tab opened from it" : "");
  undo_say(msg, has_x ? "Undo step not written (disk full?): undo is kept in memory now. "
                        "The Command window says more." : NULL);
  mem_push_undo(); /* the state this step was to hold: the edit that follows can be undone */
}

/* the disk engine's write of one step. 1: the step is on the disk and counted. 0: it is not
 * (undo off, no folder: then the memory engine took it, issue 1725). -1: the write failed;
 * nothing is counted and the file is removed (issue 1973). */
static int push_undo_disk(void)
{
    #if HAS_PIPE==1
    int pd[2];
    pid_t pid;
    FILE *diff_fd;
    #endif
    FILE *fd;
    int wr_ok = 1, slot;
    char diff_name[PATH_MAX+100]; /* overflow safe 20161122 */

    dbg(1, "push_undo(): cur_undo_ptr=%d tail_undo_ptr=%d head_undo_ptr=%d\n",
       xctx->cur_undo_ptr, xctx->tail_undo_ptr, xctx->head_undo_ptr);
    if(!init_undo()) {
      /* no directory. Either undo is off (no_undo), or the directory could not be created
       * and undo_dir_failed() just moved this context to memory undo: this push is then
       * the first one of that engine (issue 1725). */
      if(!xctx->no_undo && xctx->undo_type == 1) mem_push_undo();
      return 0;
    }
    if(xctx->no_undo)return 0;
    slot = xctx->cur_undo_ptr;
    #if HAS_POPEN==1
    my_snprintf(diff_name, S(diff_name), "gzip --fast -c > %s/undo%d",
         xctx->undo_dirname, xctx->cur_undo_ptr%MAX_UNDO);
    fd = popen(diff_name,"w");
    if(!fd) {
      fprintf(errfp, "push_undo(): failed to open write pipe %s\n", diff_name);
      xctx->no_undo=1;
      return 0;
    }
    #elif HAS_PIPE==1
    my_snprintf(diff_name, S(diff_name), "%s/undo%d", xctx->undo_dirname, xctx->cur_undo_ptr%MAX_UNDO);
    pipe(pd);
    fflush(NULL); /* flush all stdio streams before process forking */
    if((pid = fork()) ==0) {                                    /* child process */
      close(pd[1]);                                     /* close write side of pipe */
      if(!(diff_fd=freopen(diff_name,"w", stdout)))     /* redirect stdout to file diff_name */
      {
        dbg(1, "push_undo(): problems opening file %s \n",diff_name);
        _exit(1);
      }

      /* the following 2 statements are a replacement for dup2() which is not c89
       * however these are not atomic, if another thread takes stdin
       * in between we are in trouble */
      #if(HAS_DUP2)
      dup2(pd[0], 0);
      #else
      close(0); /* close stdin */
      dup(pd[0]); /* duplicate read side of pipe to stdin */
      #endif
      execlp("gzip", "gzip", "--fast", "-c", NULL);       /* replace current process with comand */
      /* never gets here */
      fprintf(errfp, "push_undo(): problems with execlp\n");
      _exit(1);
    }
    close(pd[0]);                                       /* close read side of pipe */
    fd=fdopen(pd[1],"w");
    #else /* uncompressed undo */
    my_snprintf(diff_name, S(diff_name), "%s/undo%d", xctx->undo_dirname, xctx->cur_undo_ptr%MAX_UNDO);
    fd = fopen(diff_name,"w");
    if(!fd) {
      fprintf(errfp, "push_undo(): failed to open undo file %s\n", diff_name);
      xctx->no_undo=1;
      return 0;
    }
    #endif
    write_xschem_file(fd);
    /* issue 1973: the write is checked: what the stream took, what gzip answered, and the file */
    if(ferror(fd)) wr_ok = 0;
    #if HAS_POPEN==1
    if(pclose(fd)) wr_ok = 0;
    #elif HAS_PIPE==1
    if(fclose(fd)) wr_ok = 0;
    { int st = 0; if(waitpid(pid, &st, 0) < 0 || !WIFEXITED(st) || WEXITSTATUS(st)) wr_ok = 0; }
    #else
    if(fclose(fd)) wr_ok = 0;
    #endif
    if(wr_ok && !undo_slot_on_disk(slot)) wr_ok = 0;
    if(!wr_ok) {
      my_snprintf(diff_name, S(diff_name), "%s/undo%d", xctx->undo_dirname, slot % MAX_UNDO);
      dbg(0, "push_undo(): the undo step %s could not be written\n", diff_name);
      xunlink(diff_name); /* empty or cut: never read back */
      return -1;
    }
    /* snapshot the live ids for this slot, on the SAME ring index the disk file
     * used above, before cur_undo_ptr advances (issue 0043) */
    if(!xctx->undo_ids) xctx->undo_ids = my_calloc(_ALLOC_ID_, MAX_UNDO, sizeof(Undo_ids));
    capture_undo_ids(&xctx->undo_ids[xctx->cur_undo_ptr % MAX_UNDO]);
    xctx->cur_undo_ptr++;
    xctx->head_undo_ptr = xctx->cur_undo_ptr;
    xctx->tail_undo_ptr = xctx->head_undo_ptr <= MAX_UNDO? 0: xctx->head_undo_ptr-MAX_UNDO;
    return 1;
}

void push_undo(void)
{
  if(!xctx->head_undo_ptr) xctx->undo_level = xctx->currsch; /* issue 2008: a list that starts here is this sheet's */
  undo_reread_pushed(); /* issue 2453 */
  if(push_undo_disk() < 0) undo_write_failed(); /* issue 1973 */
}

/* redo:
 * 0: undo (with push current state for allowing following redo)
 * 4: undo, do not push state for redo
 * 1: redo
 * 2: read top data from undo stack without changing undo stack
 */
void pop_undo(int redo, int set_modify_status)
{
  FILE *fd;
  char diff_name[PATH_MAX+12];
  int id_restore_slot = -1;   /* disk-undo id side-channel slot to restore (issue 0043) */
  int no_redo = 0;            /* issue 1973: the step a redo would read could not be written */
  #if HAS_PIPE==1
  int pd[2];
  pid_t pid;
  FILE *diff_fd;
  #endif

  if(xctx->no_undo) return;
  /* nothing was ever pushed to disk for this context (issues 1725, 1706): there is no file
   * to read and no name to build one from. */
  if(!xctx->undo_initialized || !xctx->undo_dirname) return;
  dbg(1, "pop_undo: redo=%d, set_modify_status=%d\n", redo, set_modify_status);
  /* ISSUE 1973: THE STEP IS LOOKED AT BEFORE THE SHEET IS CLEARED. The file this call would read
   * (the same arithmetic as below) must be on the disk and hold bytes; when it is not, nothing
   * is cleared, no pointer moves, and a sentence says it. Before, an empty or missing file read
   * as an empty sheet. */
  {
    int target = -1;
    if(redo == 1) { if(xctx->cur_undo_ptr < xctx->head_undo_ptr) target = xctx->cur_undo_ptr + 1; }
    else if(redo == 0 || redo == 4) {
      if(xctx->cur_undo_ptr != xctx->tail_undo_ptr && xctx->cur_undo_ptr > 0) target = xctx->cur_undo_ptr - 1;
    } else if(xctx->cur_undo_ptr > 0) target = xctx->cur_undo_ptr - 1;
    if(target >= 0 && !undo_slot_on_disk(target)) {
      char msg[PATH_MAX + 300];
      my_snprintf(msg, S(msg), "%s: not done, the sheet is as it was. The step it would read is "
          "missing or empty on the disk (%s/undo%d). Edits made from now on can be undone.",
          redo == 1 ? "Redo" : "Undo", xctx->undo_dirname, target % MAX_UNDO);
      undo_say(msg, NULL);
      return;
    }
  }
  if(redo == 1) {
    if(xctx->cur_undo_ptr < xctx->head_undo_ptr) {
      dbg(1, "pop_undo(): redo; cur_undo_ptr=%d tail_undo_ptr=%d head_undo_ptr=%d\n",
         xctx->cur_undo_ptr, xctx->tail_undo_ptr, xctx->head_undo_ptr);
      xctx->cur_undo_ptr++;
    } else {
      return;
    }
  } else if(redo == 0 || redo == 4) {  /* undo */
    if(xctx->cur_undo_ptr == xctx->tail_undo_ptr) return;
    dbg(1, "pop_undo(): undo; cur_undo_ptr=%d tail_undo_ptr=%d head_undo_ptr=%d\n",
       xctx->cur_undo_ptr, xctx->tail_undo_ptr, xctx->head_undo_ptr);
    if(redo == 0 && xctx->head_undo_ptr == xctx->cur_undo_ptr) {
      dbg(1, "pop_undo(): doing push_undo, head=%d  cur=%d\n", xctx->head_undo_ptr, xctx->cur_undo_ptr);
      /* issue 1973: the step a redo would read. When it cannot be written (a full disk) the
       * undo is still made, from the step that IS on the disk, and there is no redo for it:
       * the engine is not changed in the middle of an undo. */
      if(push_undo_disk() > 0) {
        xctx->head_undo_ptr--;
        xctx->cur_undo_ptr--;
      } else no_redo = 1;
    }
    /* was incremented by a previous push_undo() in netlisting code, so restore */
    if(redo == 4 && xctx->head_undo_ptr == xctx->cur_undo_ptr) xctx->head_undo_ptr--;
    if(xctx->cur_undo_ptr<=0) return; /* check undo tail */
    xctx->cur_undo_ptr--;
  } else { /* redo == 2, get data without changing undo stack */
    if(xctx->cur_undo_ptr<=0) return; /* check undo tail */
    xctx->cur_undo_ptr--; /* will be restored after building file name */
  }
  clear_drawing();
  unselect_all(1);
  /* the id side-channel slot to restore is the SAME ring index the disk file uses
   * below (cur_undo_ptr is settled here; the redo==2 ++ happens after the read) */
  id_restore_slot = xctx->cur_undo_ptr % MAX_UNDO;

  #if HAS_POPEN==1
  my_snprintf(diff_name, S(diff_name), "gzip -d -c %s/undo%d", xctx->undo_dirname, xctx->cur_undo_ptr%MAX_UNDO);
  fd=popen(diff_name, "r");
  if(!fd) {
    fprintf(errfp, "pop_undo(): failed to open read pipe %s\n", diff_name);
    xctx->no_undo=1;
    return;
  }
  #elif HAS_PIPE==1
  my_snprintf(diff_name, S(diff_name), "%s/undo%d", xctx->undo_dirname, xctx->cur_undo_ptr%MAX_UNDO);
  pipe(pd);
  fflush(NULL); /* flush all stdio streams before process forking */
  if((pid = fork())==0) {                                     /* child process */
    close(pd[0]);                                    /* close read side of pipe */
    if(!(diff_fd=freopen(diff_name,"r", stdin)))     /* redirect stdin from file name */
    {
      dbg(1, "pop_undo(): problems opening file %s \n",diff_name);
      _exit(1);
    }
    /* connect write side of pipe to stdout */
    #if HAS_DUP2
    dup2(pd[1], 1);
    #else
    close(1);    /* close stdout */
    dup(pd[1]);  /* write side of pipe --> stdout */
    #endif
    execlp("gzip", "gzip", "-d", "-c", NULL);       /* replace current process with command */
    /* never gets here */
    dbg(1, "pop_undo(): problems with execlp\n");
    _exit(1);
  }
  close(pd[1]);                                       /* close write side of pipe */
  fd=fdopen(pd[0],"r");
  #else /* uncompressed undo */
  my_snprintf(diff_name, S(diff_name), "%s/undo%d", xctx->undo_dirname, xctx->cur_undo_ptr%MAX_UNDO);
  fd=my_fopen(diff_name, fopen_read_mode);
  if(!fd) {
    fprintf(errfp, "pop_undo(): failed to open read pipe %s\n", diff_name);
    xctx->no_undo=1;
    return;
  }
  #endif
  read_xschem_file(fd);
  /* re-stamp the pre-undo session-stable ids the store funnels just overwrote with
   * fresh ones, so the apply-scope overlay and `xschem object` handles keep resolving
   * across a disk undo (issue 0043). Done here -- after the load, before synth_pin_views
   * appends transient pin-name texts -- so the non-synth text sequence matches capture. */
  if(xctx->undo_ids && id_restore_slot >= 0) restore_undo_ids(&xctx->undo_ids[id_restore_slot]);
  if(redo == 2) xctx->cur_undo_ptr++; /* restore undo stack pointer */
  if(no_redo) { /* issue 1973: nothing to redo */
    xctx->head_undo_ptr = xctx->cur_undo_ptr;
    undo_say("Undo: done. It cannot be redone (U): the step a redo reads could not be "
             "written to the disk (disk full?).", NULL);
  }

  #if HAS_POPEN==1
  pclose(fd); /* 20150326 moved before load symbols */
  #elif HAS_PIPE==1
  fclose(fd);
  waitpid(pid, NULL, 0);
  #else
  fclose(fd);
  #endif
  dbg(2, "pop_undo(): loaded file:wire=%d inst=%d\n",xctx->wires , xctx->instances);
  xctx->prep_hash_inst=0;
  xctx->prep_hash_wires=0;
  xctx->prep_net_structs=0;
  xctx->prep_hi_structs=0;
  link_symbols_to_instances(-1);
  /* disk undo serializes via write_xschem_file (save_text skips synthesized pin-name
   * views) and restores via read_xschem_file (which does not synth), so regenerate the
   * views here — mirroring load_schematic. (In-memory undo needs nothing: it snapshots
   * xctx->text wholesale, carrying owner_pin_id.) */
  synth_pin_views();
  /* set_modify(1) MUST run AFTER link_symbols_to_instances(): read_xschem_file loads
   * instances with .ptr = -1 (unresolved symbol), and set_modify(1) triggers write_backup()
   * (the autosave "~"), which would otherwise serialize an unresolved buffer — a corrupt
   * backup + save_inst() ".ptr = -1" warnings, and the state a crash-recovery/descend reload
   * would restore (issue 0072). link_symbols_to_instances() resolves every .ptr first. */
  undo_reread_popped(redo); /* issue 2453 */
  if(set_modify_status) set_modify(1);
  update_conn_cues(WIRELAYER, 0, 0);
  if(xctx->hilight_nets) {
    propagate_hilights(1, 1, XINSERT_NOREPLACE);
  }
  dbg(2, "pop_undo(): returning\n");
}

/* ISSUE 2117 -- IS THE START OF THE THING IN HAND A LINE OF THE SESSION LOG?
 * A copy after Ctrl-v, a symbol or a text taken in hand by its key, and a script's `xschem paste`
 * write no line when they start; the same thing asked in the Command window or picked in a menu
 * has its command written by the wrapper of that door (ciw_log_outcome, menu_invoke_logged,
 * dispatch_input_action()) right after the command returns. `u` gives the thing up either way,
 * and the `undo` arm of run_core() (scheduler.c) must write that press so that the log, given
 * again, ends on the session's sheet: `xschem undo` when the start is in the log (the replay
 * has the thing in hand and the line gives it up there too), a comment when it is not (the
 * replay has nothing in hand, and `xschem undo` took back an edit the session had kept).
 * So the start is noted here (hand_start_note(), from undo_gesture_note(), which every thing
 * that comes in hand calls), and a line written to the log before the next event of the user
 * is the line of that start (hand_start_line(), from the two writers in util.c;
 * hand_start_event(), from callback()). A line written later (a zoom's, with the thing still in
 * hand) is not, and a text that is a comment AS A WHOLE never is: it has a line that starts
 * with `#` and no live line (a report of the Waveforms window that a timer writes, a
 * `# failed:` or `# declined:` line; log_text_is_comment() in util.c, asked by the two
 * writers). A text with one live line counts, whatever its first line is: two lines put into
 * the Command window as one text, the first a comment and the second `xschem paste`, are that
 * paste's start (rows C-comment-first of the suite). A typed line of the Command window
 * and a menu's pick close the wait where they BEGIN (`xschem log_action -reset`, scheduler.c,
 * calls hand_start_event()): a `xschem paste` typed there still counts (its note comes during
 * the command, its line after it), a line typed AFTER a keyed Ctrl-v does not.
 * THE NOTE IS THE WINDOW'S (xctx->hand_start_fresh, xctx->hand_start_logged, beside
 * gest_undo_kind): each tab and window answers for its own thing in hand. As one record for
 * the whole program, a thing taken in hand in a second tab took it, and the first tab's `u`
 * wrote the comment for a paste whose start IS a line of the log: that replay ended with the
 * copy in hand (rows TT1, TT2 of test_thing_in_hand_given_up_by_u_2117). */
void hand_start_note(void)
{
  if(!xctx) return;
  xctx->hand_start_fresh = 1;
  xctx->hand_start_logged = 0;
}

void hand_start_event(void)
{
  if(xctx) xctx->hand_start_fresh = 0;
}

void hand_start_line(void)
{
  if(xctx && xctx->hand_start_fresh) xctx->hand_start_logged = 1;
}

int hand_start_in_log(void)
{
  return xctx && xctx->hand_start_logged;
}

/* ISSUE 2303 -- A START THAT LETS THE SELECTION GO AND ENDS IN NO PUT-DOWN HAS ONE LINE IN THE
 * LOG'S FILE. A placement begun by its key, by a form of ours or by a script's call lets the
 * selection go when it starts and writes no line; its put-down's line says so for it (the word
 * PUT_DOWN_SELECTS; a paste's `xschem paste dx dy`). Where no put-down follows, nothing said it:
 * V1 clicked, `t` and Escape ended with nothing selected in the session and with V1 in the log
 * given again, and the Delete key then took V1 there alone; with the word on the put-down's
 * line, a thing put down and then a second start given up (the instance form, which takes the
 * next symbol in hand after every put-down) ended with the thing put down selected in the
 * replay alone. Not written where a thing in hand is given up: the key `t` whose form is
 * closed with nothing typed lets the selection go and takes nothing in hand, and Escape, `u`,
 * the Delete key, a form's Close and another tool's key each give up by a road of their own.
 * So the place is where the selection is LET GO, and the line is written late:
 * - start_let_go_note(), called by a start right before its unselect_all(): with a selection
 *   to let go (the test of the `unselect_all` arm of xschem()) and the log on, the window is
 *   marked. The mark is the window's, as the note of a thing in hand is (hand_start_note()).
 * - A start that HAS a line of its own (typed in the Command window, picked in a menu) lets
 *   the selection go again when that line is given again, and gets no second line. Its line
 *   is the one the door's wrapper writes right after the command: the wrappers (ciw_exec,
 *   menu_invoke_logged, menu_action_logged and their kin) begin with `xschem log_action
 *   -reset`, ask `xschem log_action -emitted` when the command is back and then write the
 *   command's line at once. start_let_go_scope() follows those two calls; a mark made between
 *   them is `fresh`, and a live line written right after the question takes a fresh mark off
 *   (start_let_go_due(1) answers 0). An event of the drawing area ends the wait and ends the
 *   door's command too (a door that begins with `-reset` and never asks, ase::ui::run_key_logged
 *   or a command that raised, left the next key's start looking like a start inside it), and
 *   so does the question itself where the command has written a line of its own by then: the wrapper
 *   writes none after it, so the next live line is somebody else's (`xschem create_instance`
 *   writes the form's line and THEN takes the form's symbol in hand; that line, a comment
 *   since issue 2329, lets nothing go when it is given again). NOT the
 *   looser rule of hand_start_line() ("a line before the next event of the user"): the key
 *   `t` with its form closed, then a tab's button, writes that tab's line with no event of
 *   the drawing area between, and the mark was taken for a start with a line. Where this
 *   rule errs it errs to one line more in the file, which given again lets go what the
 *   start's own line lets go anyway.
 * - start_let_go_put_down(): the put-down's line that selects what it made takes the mark off
 *   and nothing more is written.
 * - Before the next line of the log, a comment's too, and when xschem ends (xwin_exit()), a
 *   marked window first writes START_LET_GO_LINE to the file alone (the rule of issue 2278: a
 *   deselect xschem made is not shown in the Command window), and the mark is off
 *   (start_let_go_due(), start_let_go_at_end(), start_let_go_write(): the writers of util.c).
 *   A click's held line is older than the mark and is written before it.
 * - WHERE A MARK HAS ITS LINE. The line names no window: given again it acts in the window
 *   the replay stands in when it reads it. The tabs of the one window (the contexts with an
 *   empty top_path: they share the main window) each write a line that moves a replay when
 *   the tab in front changes, and that line is written when the new tab IS in front: so the
 *   marks of ALL the tabs are asked before every line, and the line of the tab that was left
 *   stands before the line that leaves it (asked of the tab in front alone, a start given up
 *   in one tab and then the `+` of the tab bar left that tab's selection standing in the
 *   replay). The pointer's crossing between two SEPARATE schematic windows (a tab taken out
 *   by `Detach to window`, a window of the window interface, a window a script made) writes
 *   no line, so a log cannot say which of the two a replay stands in when it reads the line
 *   of a start: read in the other window the line let THAT window's selection go, and the
 *   replay kept a text the session had deleted. So the line is written only while NO open
 *   context is a separate schematic window: a context with a non-empty top_path that is no
 *   Waveforms window (start_let_go_own()). While one is open every mark that is asked is
 *   taken off unwritten, before a line and at xschem's end (start_let_go_at_end()) alike,
 *   and the log is for that start what it was before this issue. Once that window is closed
 *   (its `xschem new_schematic destroy` line moves a replay back) a start given up after it
 *   has its line again. A Waveforms window (wave_viewer) is no schematic window: it does not
 *   turn the line off, and a line written while it is the current context brings the marks
 *   out as a line of the sheet does. A context is counted as a schematic window from its
 *   making until `xschem set wave_viewer 1` makes it a Waveforms window: a mark asked in
 *   between has no line.
 * Given again the line lets the whole selection go when nothing is in hand or being drawn and
 * does nothing when something is (the `unselect_all` arm, scheduler.c): no step, no `*`.
 * A window that is closed takes its mark with it (the mark is a field of its context).
 * Rows L, G and X of tests/headless/test_put_down_selects_2303.tcl. */
/* 1: a wrapper's command runs; 2: it asked whether the command logged itself and was told no */
static int start_let_go_wrap = 0;

/* what: 1 a wrapper begins (`xschem log_action -reset`), 2 it asks (`-emitted`), 0 an event of
 * the drawing area (callback()) */
void start_let_go_scope(int what)
{
  if(what == 1) start_let_go_wrap = 1;
  else if(what == 2) {
    if(start_let_go_wrap != 1) return;
    if(!actionlog_cmd_logged) { start_let_go_wrap = 2; return; } /* the wrapper's line comes now */
    start_let_go_wrap = 0; /* the command wrote its own line: the wrapper writes none */
  }
  else start_let_go_wrap = 0; /* no door's command and no question outlasts an event of the drawing area */
  if(xctx) xctx->start_let_go_fresh = 0;
}

void start_let_go_note(void)
{
  if(!xctx || !log_action_on()) return;
  if(!((xctx->ui_state & SELECTION) || xctx->lastsel || xctx->pin_sel_active)) return;
  xctx->start_let_go = 1;
  xctx->start_let_go_fresh = (start_let_go_wrap == 1);
}

void start_let_go_put_down(void)
{
  if(xctx) xctx->start_let_go = xctx->start_let_go_fresh = 0;
}

static int start_let_go_tab(const Xschem_ctx *c)
{
  return !(c->top_path && c->top_path[0]);
}

/* 1: a start's line may be written now: no open context is a separate schematic window. See
 * WHERE A MARK HAS ITS LINE above. */
static int start_let_go_own(void)
{
  int i;
  Xschem_ctx **ctx = get_save_xctx();
  if(xctx && !start_let_go_tab(xctx) && !xctx->wave_viewer) return 0;
  for(i = 0; i < MAX_NEW_WINDOWS; ++i) {
    if(ctx[i] && !start_let_go_tab(ctx[i]) && !ctx[i]->wave_viewer) return 0;
  }
  return 1;
}

/* asked by a door's wrapper when its command is back (`xschem get start_let_go`): what the
 * window in front holds of a selection that a start let go. 0: no mark; 1: a mark whose line
 * the next writer of the log puts before its own; 2: a mark that gets no line, because a
 * separate schematic window is open (WHERE A MARK HAS ITS LINE above). Read only: the mark
 * stays as it is. Issue 2373: with 2, the wrapper of a pick that would leave no opening line
 * writes the pick's command, which lets the selection go when it is given again; with 1 or 2
 * the line of a pick that ended what stood armed lets the selection go too (menu_pick_let_go,
 * menu_pick_ended_line, action_registry.tcl). */
int start_let_go_state(void)
{
  if(!xctx || !xctx->start_let_go) return 0;
  return start_let_go_own() ? 1 : 2;
}

/* asked by a writer of the log right before its line (live_line: the text is no comment and no
 * click's held line): 1 = the line of a marked window is due first. The marks are off either way. */
int start_let_go_due(int live_line)
{
  int i, due = 0, own = start_let_go_own();
  Xschem_ctx **ctx = get_save_xctx();
  if(xctx && xctx->start_let_go) {
    if(!(live_line && xctx->start_let_go_fresh && start_let_go_wrap == 2) && own) due = 1;
    xctx->start_let_go = xctx->start_let_go_fresh = 0;
  }
  if(start_let_go_wrap == 2) start_let_go_wrap = 0; /* the wrapper's line, or another's: its wait is over */
  for(i = 0; i < MAX_NEW_WINDOWS; ++i) {
    if(!ctx[i] || ctx[i] == xctx || !ctx[i]->start_let_go) continue;
    if(own) due = 1;
    ctx[i]->start_let_go = ctx[i]->start_let_go_fresh = 0;
  }
  return due;
}

/* xschem ends (xwin_exit()): 1 = a start's line is the last of the log. The same test as
 * before a line, with nobody writing after it. */
int start_let_go_at_end(void)
{
  int i, due = 0, own = start_let_go_own();
  Xschem_ctx **ctx = get_save_xctx();
  if(xctx && xctx->start_let_go) {
    if(own) due = 1;
    xctx->start_let_go = xctx->start_let_go_fresh = 0;
  }
  for(i = 0; i < MAX_NEW_WINDOWS; ++i) {
    if(!ctx[i] || ctx[i] == xctx || !ctx[i]->start_let_go) continue;
    if(own) due = 1;
    ctx[i]->start_let_go = ctx[i]->start_let_go_fresh = 0;
  }
  return due;
}

/* ISSUES 1976, 1977 -- see xctx->gest_undo_kind (xschem.h). The three counters are the whole
 * state of the undo list for both engines (disk here, memory in in_memory_undo.c), so these work
 * for either. Called just BEFORE the push a gesture makes when it starts. */
void undo_gesture_note(int kind)
{
  if(!xctx) return;
  if(kind == GEST_UNDO_PLACE || kind == GEST_UNDO_PASTE) hand_start_note(); /* issue 2117 */
  xctx->gest_undo_kind = kind;
  xctx->gest_undo_cur = xctx->cur_undo_ptr;
  xctx->gest_undo_head = xctx->head_undo_ptr;
  xctx->gest_undo_tail = xctx->tail_undo_ptr;
}

/* 1 while the note of this kind still describes the list: exactly ONE push since it was taken,
 * and nothing else (no undo, no redo, no second push, undo not switched off). */
int undo_gesture_holds(int kind)
{
  if(!xctx || xctx->no_undo || !kind || xctx->gest_undo_kind != kind) return 0;
  return xctx->cur_undo_ptr == xctx->gest_undo_cur + 1 && xctx->head_undo_ptr == xctx->cur_undo_ptr;
}

/* Take the gesture's push back: the list is as it was before the gesture started, the steps that
 * could be redone included (the push wrote only the slot of the current position, with the sheet
 * as it stood, which is what that slot holds for a redo list). The one thing a push cannot give
 * back is the oldest step of a FULL list, whose slot it wrote over: the tail then stays where
 * the push moved it, as it does for any edit. The caller removes what the gesture put on the
 * sheet. Returns 1 if the list was put back; 0 = the note no longer holds, nothing was touched
 * and the caller falls back on what it did before these issues. The note is used up. */
int undo_gesture_drop(int kind)
{
  int t;
  if(!undo_gesture_holds(kind)) {
    if(xctx && xctx->gest_undo_kind == kind) xctx->gest_undo_kind = 0;
    return 0;
  }
  t = (xctx->gest_undo_cur + 1 <= MAX_UNDO) ? 0 : xctx->gest_undo_cur + 1 - MAX_UNDO;
  xctx->cur_undo_ptr = xctx->gest_undo_cur;
  xctx->head_undo_ptr = xctx->gest_undo_head;
  xctx->tail_undo_ptr = xctx->gest_undo_tail > t ? xctx->gest_undo_tail : t;
  xctx->gest_undo_kind = 0;
  xctx->gest_undo_gave = 1;
  return 1;
}

/* ISSUE 2008 -- THE UNDO LIST IS KEPT ACROSS A LOOK INTO A BLOCK. What is put aside and why is at
 * Undo_park (xschem.h). Three moments:
 *   undo_park_level()  the way down, just before the level counter moves: the list of the sheet
 *                      that is left goes aside when the sheet will provably come back as it is;
 *   undo_park_leave()  the way back up, before the load: was anything changed below, and is the
 *                      file that brings the sheet back still the one of the way down;
 *   undo_park_back()   after the load: the list is the window's again, or it stays empty.
 * In doubt the list is empty, as it was at every way up before this issue. Rows of
 * tests/headless/test_undo_kept_across_a_look_2008.tcl. */
static int undo_park_keep = 0; /* set while undo_park_back() gives up the storage of the level
                                * below: the lists put aside for the levels above stay */
static int undo_park_why = 0;  /* issue 2048: what undo_park_leave() found (UNDO_WHY_*), for the
                                * undo_park_back() of the same way up */

/* issue 2048: the way up is over and the list of the sheet that came back is not there (why != 0):
 * noted with the sheet's name, for `u` (undo_park_say()) */
static void undo_park_gone(int why)
{
  if(why == UNDO_WHY_KEPT) why = 0;
  xctx->undo_gone = why;
  xctx->undo_gone_cell[0] = '\0';
  if(why && xctx->sch[xctx->currsch])
    my_strncpy(xctx->undo_gone_cell, xctx->sch[xctx->currsch], S(xctx->undo_gone_cell));
}

/* a record is given up, with the storage of a list that is put aside in it */
static void undo_park_free(Undo_park *p)
{
  int i;
  char name[PATH_MAX + 40];
  if(p->on) {
    if(p->dirname) {
      for(i = 0; i < MAX_UNDO; ++i) {
        my_snprintf(name, S(name), "%s/undo%d", p->dirname, i);
        xunlink(name);
      }
      rmdir(p->dirname);
    }
    if(p->ids) {
      for(i = 0; i < MAX_UNDO; ++i) free_undo_ids_slot(&p->ids[i]);
      my_free(_ALLOC_ID_, &p->ids);
    }
    mem_undo_park_free(&p->slots, p->slots_init);
  }
  my_free(_ALLOC_ID_, &p->dirname);
  my_free(_ALLOC_ID_, &p->cell);
  my_free(_ALLOC_ID_, &p->file);
  my_free(_ALLOC_ID_, &p->below);
  memset(p, 0, sizeof(Undo_park));
}

static void undo_trip_gone(void); /* issue 2118, below */

/* the window's undo is deleted (a close, Quit, the engine switched): every list put aside goes */
void undo_park_drop_all(void)
{
  int i;
  if(!xctx) return;
  xctx->undo_gone = 0; /* issue 2048: the list is deleted for another reason now */
  if(undo_park_keep) return;
  for(i = 0; i < CADMAXHIER; ++i) undo_park_free(&xctx->undo_park[i]);
  undo_trip_gone(); /* issue 2118: and the list a trip of ASE-L put aside from this window */
}

/* the list was emptied (a load): what was put aside for the level now shown, or for one below
 * it, is of a way down that is over (File > Open or a reload inside a block: level 0 again).
 * A level above keeps its own, and so does the one undo_park_leave() is giving back. */
void undo_park_cleared(void)
{
  int i;
  if(!xctx) return;
  xctx->undo_level = xctx->currsch; /* the list starts anew, for the sheet of this level */
  xctx->undo_gone = 0; /* issue 2048: emptied for another reason now (a way up notes its own afterwards) */
  if(undo_park_keep) return;
  for(i = xctx->currsch < 0 ? 0 : xctx->currsch; i < CADMAXHIER; ++i) {
    if(xctx->undo_park[i].on != 2) undo_park_free(&xctx->undo_park[i]);
  }
}

/* a signal ends xschem while the window is inside a block (sig_handler(), main.c): the step files
 * of the sheets above wait in folders of their own, and each is kept under its own cell's name,
 * as the emergency save keeps the folder of the sheet shown. Returns how many were kept. */
int undo_park_emergency(void)
{
  int i, n = 0;
  char prefix[PATH_MAX];
  const char *dir;
  if(!xctx) return 0;
  for(i = 0; i < CADMAXHIER; ++i) {
    Undo_park *p = &xctx->undo_park[i];
    if(p->on != 1 || !p->dirname || !p->cell) continue;
    my_snprintf(prefix, S(prefix), "xschem_emergencysave_%s_", get_cell(p->cell, 0));
    if(!(dir = create_tmpdir(prefix))) continue;
    if(rename(p->dirname, dir)) {
      fprintf(errfp, "rename dir %s to %s failed\n", p->dirname, dir);
      continue;
    }
    fprintf(errfp, "EMERGENCY SAVE DIR: %s\n", dir);
    n++;
  }
  return n;
}

/* is something in hand that will not come back with the sheet?
 * 1: a thing that a placement or a copy made and has not put down (a symbol, a text, a pin, a
 *    copy after Ctrl-v). The way down's write leaves it out of the autosave file (in_hand_begin(),
 *    issues 1956, 2005) and it does not come back; the one step it took when it started is the
 *    caller's to take back (issue 2049).
 * 2: a move or a copy under way, or a placement that the writers do not know: as before issue
 *    2049, the list is not kept.
 * 0: nothing; also a block that was CUT and hangs (a paste with no creator's note): it is
 *    written, comes back put down, and its step is the one `u` takes it off with. */
static int undo_park_in_hand(void)
{
  int skip;
  in_hand_begin();
  skip = backup_skip_in_hand;
  backup_skip_in_hand = 0;
  if(skip) return 1;
  if(xctx->ui_state & STARTMERGE) return 0;
  if(xctx->ui_state & (STARTMOVE | STARTCOPY | PLACE_SYMBOL | PLACE_TEXT | START_SYMPIN)) return 2;
  return 0;
}

/* 1 when the file holds, byte for byte, the sheet as it is written now: the way up reads that
 * file, and a second tab on the same cell, another session or another program can write it.
 * Written as the way down's own write does (write_backup_leaving()): without what is in hand */
static int undo_park_file_is_sheet(const char *bak)
{
  FILE *a, *b;
  int ca, cb, same = 1;
  a = tmpfile();
  if(!a) return 0;
  in_hand_begin();
  write_xschem_file(a);
  backup_skip_in_hand = 0;
  if(ferror(a) || fflush(a)) { fclose(a); return 0; }
  rewind(a);
  b = fopen(bak, "r");
  if(!b) { fclose(a); return 0; }
  do {
    ca = fgetc(a);
    cb = fgetc(b);
    if(ca != cb) { same = 0; break; }
  } while(ca != EOF);
  fclose(a);
  fclose(b);
  return same;
}

/* THE WAY DOWN. Called by descend_schematic() and descend_symbol() for the level they leave, after
 * every refusal and just before the level counter moves; `below` is the file about to be opened,
 * `titled` says that the load which follows empties the list (the user's own way down; the quiet
 * walks keep the list in the window and are as they were). The list goes aside only when
 *  - it holds a step, it is the list of this sheet (xctx->undo_level), and nothing is in hand
 *    (undo_park_in_hand());
 *  - the sheet has unsaved edits and this window's autosave file holds it byte for byte (the file
 *    go_back() reads: sch_backup_mine[]), or it has none and the cell's file holds it byte for byte
 *    (the file go_back() reads then).
 * What that file is (device, inode, size, time) is noted for the way up. */
void undo_park_level(const char *below, int titled)
{
  int i, lev = xctx->currsch, hand;
  Undo_park *p;
  char bak[PATH_MAX];
  const char *name, *file;
  struct stat sb;

  if(lev < 0 || lev >= CADMAXHIER) return;
  /* a record of an earlier way down from this level or from one below it is over */
  for(i = lev; i < CADMAXHIER; ++i) undo_park_free(&xctx->undo_park[i]);
  xctx->undo_why[lev] = 0; /* issue 2048: nothing to say, unless a line below notes a list that `u` could walk */
  if(!titled) {
    /* no file below: an embedded symbol, whose load empties the list (a quiet walk names a file
     * and keeps the list in the window) */
    if(!below && !xctx->no_undo && xctx->undo_level == lev && xctx->cur_undo_ptr > xctx->tail_undo_ptr)
      xctx->undo_why[lev] = UNDO_WHY_EMBEDDED;
    return;
  }
  p = &xctx->undo_park[lev];
  p->way = 1;
  my_strdup2(_ALLOC_ID_, &p->below, below ? below : "");
  backup_file_stamp(p->below, p->below_stamp, S(p->below_stamp));
  if(xctx->no_undo || xctx->head_undo_ptr <= 0) return; /* no step: nothing to keep */
  if(xctx->undo_type == 0 && (!xctx->undo_initialized || !xctx->undo_dirname)) return;
  /* the list in the window is not this sheet's: a level above was left by a quiet way (`xschem
   * descend <n> 0`), which keeps the list of the sheet it leaves in the window. Put aside here it
   * would come back to THIS level, and `u` would put the sheet above under this sheet's name.
   * The load that follows empties it, as it did */
  if(xctx->undo_level != lev) return;
  /* ISSUE 2049: A THING IN HAND COSTS ITS ONE STEP ONLY. What a placement or a copy made and has
   * not put down does not come back, so the step it took when it started would show nothing at
   * `u`: that step is taken back here, as Escape takes it back (undo_gesture_drop(), issues 1976,
   * 1977), and the rest of the list is kept. Only while the note of that step still holds (one
   * push since it was taken and nothing else); otherwise, and for a move or a copy under way,
   * the list is not kept, as before. */
  hand = undo_park_in_hand();
  if(hand == 1 && !((xctx->gest_undo_kind == GEST_UNDO_PLACE || xctx->gest_undo_kind == GEST_UNDO_PASTE) &&
                    undo_gesture_drop(xctx->gest_undo_kind))) hand = 2;
  /* issue 2048: from here on a list that does not come back is one `u` could have walked */
  if(xctx->cur_undo_ptr > xctx->tail_undo_ptr) xctx->undo_why[lev] = hand == 2 ? UNDO_WHY_HAND : UNDO_WHY_SHEET;
  if(hand == 2) return;
  if(xctx->head_undo_ptr <= 0) return; /* that one step was the whole list */
  name = xctx->sch[lev];
  if(!name || !name[0]) return;
  if(xctx->modified) {
    if(!xctx->sch_backup_mine[lev] || xctx->backup_ahead) return;
    if(!backup_file_name(bak, S(bak), name) || !backup_is_as_noted(bak)) return;
    if(!undo_park_file_is_sheet(bak)) return;
    file = bak;
  } else {
    /* no unsaved edit: the cell's file is what the way up reads. A sheet with a list and no
     * flag was saved by this session, so the file holds it byte for byte; one whose flag was
     * taken off by a script, or whose file something else wrote since, does not */
    if(stat(name, &sb) || !S_ISREG(sb.st_mode) || !undo_park_file_is_sheet(name)) return;
    file = name;
  }
  backup_file_stamp(file, p->stamp, S(p->stamp));
  if(!p->stamp[0]) return;
  p->mine = xctx->modified ? 1 : 0;
  my_strdup2(_ALLOC_ID_, &p->cell, name);
  my_strdup2(_ALLOC_ID_, &p->file, file);
  p->kind = xctx->undo_type;
  p->cur = xctx->cur_undo_ptr;
  p->head = xctx->head_undo_ptr;
  p->tail = xctx->tail_undo_ptr;
  p->reread = xctx->undo_reread;
  p->cut_cur = xctx->cut_undo_cur;
  if(p->kind == 0) {
    p->dirname = xctx->undo_dirname;
    p->ids = xctx->undo_ids;
    xctx->undo_dirname = NULL;
    xctx->undo_ids = NULL;
    xctx->undo_initialized = 0;
  } else {
    mem_undo_park(&p->slots, &p->slots_init);
  }
  xctx->cur_undo_ptr = xctx->head_undo_ptr = xctx->tail_undo_ptr = 0;
  p->on = 1;
  if(xctx->undo_why[lev]) xctx->undo_why[lev] = UNDO_WHY_KEPT; /* issue 2048: the way up says why, if it does not come back */
}

/* THE WAY BACK UP, BEFORE THE LOAD. Called by go_back() once the level counter is back on the
 * level that was left (and after its question about the sheet below was answered).
 * Changed below: a step that stayed on the list of the level below, a sheet there with unsaved
 * edits (answered No a moment ago), or the file that was opened below written since. Then every
 * list put aside in this window is given up: a block edited two levels down empties the list of
 * the bench as well.
 * Otherwise the list of this level is marked to come back when the file that brings the sheet back
 * is the one of the way down, the undo engine is the one the list was taken in, and the level is
 * the same cell. */
void undo_park_leave(void)
{
  int i, lev = xctx->currsch, changed, why;
  Undo_park *p;
  char now[160];

  undo_park_why = 0;
  if(lev < 0 || lev >= CADMAXHIER) return;
  /* issue 2048: what was noted at the way down. A list that was put aside and whose record is
   * gone went with the window's undo (undo_park_drop_all(): the undo kind switched below) */
  why = xctx->undo_why[lev];
  xctx->undo_why[lev] = 0;
  p = &xctx->undo_park[lev];
  if(!p->way) { /* left by a quiet walk or into an embedded symbol: as it was */
    undo_park_why = why == UNDO_WHY_KEPT ? UNDO_WHY_KIND : why;
    return;
  }
  /* ISSUE 2047: THE SHEET BELOW IS COMPARED WITH WHAT IT WAS AT THE WAY DOWN, NOT ITS `*`. What
   * the window holds of the sheet below leaves it now: an edit that was taken back with `u`, or
   * given up with No a moment ago, is gone, and the sheet below is what its file holds. That
   * file is compared with what it was at the way down (device, inode, size, time): the same, and
   * nothing was changed below. A save below wrote the file: changed, as before. With no file to
   * compare (the way down opened none) the rule of before stays: a step left on the list below
   * or a sheet with unsaved edits is a change. */
  backup_file_stamp(p->below, now, S(now));
  changed = strcmp(now, p->below_stamp) ? 1 : 0;
  if(!p->below_stamp[0] &&
     (xctx->cur_undo_ptr || xctx->head_undo_ptr || xctx->tail_undo_ptr || xctx->modified)) changed = 1;
  if(changed) {
    for(i = 0; i <= lev; ++i) {
      /* issue 2048: ...and that is what `u` says on every sheet above whose list goes with it */
      if(xctx->undo_why[i] == UNDO_WHY_KEPT) xctx->undo_why[i] = UNDO_WHY_BELOW;
      undo_park_free(&xctx->undo_park[i]);
    }
    undo_park_why = why == UNDO_WHY_KEPT ? UNDO_WHY_BELOW : why;
    /* the steps left in the window are of the sheet below, which leaves it now. The load that
     * follows empties them, except after a way up that does not reset (`xschem go_back 2`),
     * where `u` then put the sheet below under this level's name: emptied here for both */
    xctx->clear_undo();
    return;
  }
  if(p->on) backup_file_stamp(p->file, now, S(now));
  if(!p->on || p->kind != xctx->undo_type || xctx->no_undo || !xctx->sch[lev] || strcmp(p->cell, xctx->sch[lev]) ||
     p->mine != (xctx->sch_backup_mine[lev] ? 1 : 0) || strcmp(now, p->stamp)) {
    if(why == UNDO_WHY_KEPT) why = (p->kind != xctx->undo_type || xctx->no_undo) ? UNDO_WHY_KIND : UNDO_WHY_SHEET;
    undo_park_why = why;
    undo_park_free(p);
    /* issue 2047: steps of the sheet below can stand in the window here now (an edit taken back
     * or given up): they leave with it, as in the arm above */
    xctx->clear_undo();
    return;
  }
  p->on = 2;
  undo_park_why = why; /* undo_park_back() may still find the sheet came back otherwise */
}

/* ...AND AFTER IT. The sheet is in the window: with unsaved edits when it was carried in the
 * autosave file, without when the cell's file was read (and that file still the one noted). The
 * storage the level below took is given up, the level's own is the window's again with its three
 * numbers: `u` and `U` go on where they stood before the way down. */
void undo_park_back(void)
{
  int lev = xctx->currsch, ok, why = undo_park_why;
  Undo_park *p;
  char now[160];

  undo_park_why = 0;
  if(lev < 0 || lev >= CADMAXHIER) return;
  p = &xctx->undo_park[lev];
  /* a note is only ever put up here: a way up that has none to give (a quiet walk made on the
   * sheet afterwards) leaves the one that stands */
  if(p->on != 2) { undo_park_free(p); if(why) undo_park_gone(why); return; }
  ok = p->kind == xctx->undo_type && !xctx->no_undo && (xctx->modified ? 1 : 0) == p->mine;
  if(ok && !p->mine) {
    backup_file_stamp(p->file, now, S(now));
    if(strcmp(now, p->stamp)) ok = 0;
  }
  if(!ok) {
    undo_park_free(p);
    xctx->clear_undo(); /* issue 2047: steps of the sheet below may stand in the window (undo_park_leave()) */
    if(why == UNDO_WHY_KEPT) undo_park_gone(UNDO_WHY_SHEET);
    return;
  }
  undo_park_keep = 1;
  if(p->kind == 0) {
    delete_undo(); /* the folder and the ids of the level below */
    xctx->undo_dirname = p->dirname;
    xctx->undo_ids = p->ids;
    p->dirname = NULL;
    p->ids = NULL;
    xctx->undo_initialized = 1;
  } else {
    mem_undo_unpark(&p->slots, p->slots_init);
  }
  undo_park_keep = 0;
  xctx->cur_undo_ptr = p->cur;
  xctx->head_undo_ptr = p->head;
  xctx->tail_undo_ptr = p->tail;
  xctx->undo_reread = p->reread;
  /* the place of a cut's step belongs to the list (issue 2005): the load a moment ago set it to
   * "not known", and with the list back `u` can take the cut back again. A Ctrl-v after that is
   * a copy of a block that is on the sheet, and stays out of every write while it hangs */
  xctx->cut_undo_cur = p->cut_cur;
  xctx->gest_undo_kind = 0; /* a gesture's note is of a list that is not this one */
  /* ...and so is the note of a run of wire or line pieces (issues 2007, 2045): a wire or a line
   * begun below stays in hand across the way up, and its note of the list below can read the
   * same two numbers as the list that comes back here (issue 2047 gives it back after pieces
   * put down below and answered No). `u` then took a step of THIS sheet back as a piece of that
   * run and left the line in hand (wire_run_step(), actions.c). The run starts anew where the
   * thing in hand starts, as where that function finds a run it cannot step: `u` gives the
   * thing up and takes nothing back. Row J-5, J-6 of test_u_gives_up_a_line_or_a_shape_2045. */
  xctx->wire_run_n = xctx->wire_run_top = 0;
  xctx->wire_run_x[0] = xctx->nl_x1; xctx->wire_run_y[0] = xctx->nl_y1;
  xctx->wire_run_cur = xctx->cur_undo_ptr; xctx->wire_run_head = xctx->head_undo_ptr;
  xctx->undo_level = lev;
  op_values_undo_cleared();
  p->on = 0;
  undo_park_free(p);
}

/* issue 2178: the reasons of the same record after a trip of ASE-L to the design and back
 * (undo_trip_back(), below), after those of a look (UNDO_WHY_*, xschem.h) */
#define UNDO_WHY_TRIP_SHEET 7 /* it could not be proved that the sheet came back as it was left */
#define UNDO_WHY_TRIP_HAND 8  /* something was in hand when the trip started: the trip gave it up */
#define UNDO_WHY_TRIP_KIND 9  /* the undo was switched off, or to the other kind, during the trip */

/* ISSUE 2048 -- `u` ON A LIST THAT A WAY DOWN AND UP GAVE UP SAYS WHY. Called for the user's `u`
 * (run_core(), scheduler.c) just before the pop, which does nothing on an empty list. Said only
 * while it is true: the sheet shown is the one that came back (undo_gone_cell), its list did not
 * come back with it (undo_park_gone()) and nothing has been put on the list since (the three
 * numbers are still zero). Everything that empties or deletes the list for another reason takes
 * the note off (undo_park_cleared(), undo_park_drop_all()). One sentence in the status line; the
 * Command window gets it with the sheet's name (undo_say()).
 * Issue 2178: the same at `u` after a trip of ASE-L that could not keep the list (undo_trip_back()
 * notes why in the same record), in words of the trip. */
void undo_park_say(void)
{
  static const char *why[] = { "", "",
    "a sheet below, or its file, was changed",
    "something was in hand at the way down",
    "this sheet may not be as it was left",
    "it went into an embedded symbol",
    "the undo was switched while below",
    /* issue 2178: after a trip of ASE-L to the design and back (undo_trip_back()) */
    "this sheet may not be as it was left",
    "a thing in hand was given up",
    "the undo was switched meanwhile" };
  char msg[PATH_MAX + 300], brief[300];
  const char *name;

  if(!xctx || xctx->no_undo) return;
  if(xctx->undo_gone < UNDO_WHY_BELOW || xctx->undo_gone > UNDO_WHY_TRIP_KIND) return;
  if(xctx->cur_undo_ptr || xctx->head_undo_ptr || xctx->tail_undo_ptr) return;
  name = xctx->sch[xctx->currsch];
  if(!name || strcmp(name, xctx->undo_gone_cell)) return;
  if(xctx->undo_gone >= UNDO_WHY_TRIP_SHEET) {
    /* issue 2178: the short form names ASE-L first; the status line is cut at the window's edge */
    my_snprintf(brief, S(brief), "Undo: nothing to take back after ASE-L went up and back: %s.",
                why[xctx->undo_gone]);
    my_snprintf(msg, S(msg), "Undo: nothing to take back on %s after ASE-L took this window up to the "
                "design and back: %s. Edits made from now on can be undone.", get_cell_w_ext(name, 0),
                why[xctx->undo_gone]);
  } else {
    my_snprintf(brief, S(brief), "Undo: nothing to take back after going down and up: %s.",
                why[xctx->undo_gone]);
    my_snprintf(msg, S(msg), "Undo: nothing to take back on %s after going down and up: %s. "
                "Edits made from now on can be undone.", get_cell_w_ext(name, 0), why[xctx->undo_gone]);
  }
  undo_say(msg, brief);
}

/* ISSUE 2047 -- THE LIST IN THE WINDOW IS THE LIST OF A SHEET ABOVE THE ONE SHOWN. A way down that
 * keeps the list in the window (a script's `xschem descend <n> 0`; the annotations' walk comes
 * back up before anyone presses a key) leaves the list of the sheet it left there, and `u` then
 * put that sheet into the window of the block and wrote it to the block's autosave file. Asked
 * where a `u` or a `U` starts its pop (run_core(), scheduler.c; not in pop_undo() or
 * mem_pop_undo(), which the netlister and the quiet walks call). Returns 1 when the list is of a
 * level above (xctx->undo_level, issue 2008's record) and holds something: nothing is taken back
 * or put again, no file is written, and one sentence says why. An empty list is nobody's: 0. */
int undo_park_other_level(const char *what)
{
  char msg[PATH_MAX + 300], brief[200];

  if(!xctx || xctx->no_undo || xctx->undo_level < 0 || xctx->undo_level >= xctx->currsch) return 0;
  if(!xctx->cur_undo_ptr && !xctx->head_undo_ptr && !xctx->tail_undo_ptr) return 0;
  my_snprintf(brief, S(brief), "%s: nothing done: the undo list in this window is of a sheet above.", what);
  my_snprintf(msg, S(msg), "%s: not done, the sheet is as it was. The undo list in this window is not this "
              "sheet's: it is the list of %s, a sheet above, left here by a way down that keeps it.", what,
              xctx->sch[xctx->undo_level] ? get_cell_w_ext(xctx->sch[xctx->undo_level], 0) : "");
  undo_say(msg, brief);
  return 1;
}

/* ISSUE 2118 -- THE UNDO LIST OF THE SHEET THAT ASE-L'S TRIP LEAVES FROM IS KEPT ACROSS THE TRIP.
 * ASE-L netlists the design from wherever the window stands: from inside a block it goes up to
 * the bench and comes back down (ase::with_design_current, ase.tcl). The way up empties the list
 * (the load of go_back()), the way back down reads the block afresh, and its unsaved edits come
 * back from the autosave file (`xschem load_backup`): the sheet is as it was, and `u` found
 * nothing to take back. The trip now puts the list of the sheet it leaves from aside before it
 * moves (undo_trip_park(), `xschem undo_trip park`): whole and out of reach, as a look into a
 * block keeps the list of the sheet above (Undo_park, xschem.h), together with the sheet as it
 * is written at that moment. Home again, undo_trip_back() (`xschem undo_trip back`) gives the
 * list back only when the window, the level and the cell are the ones it was taken from, the
 * undo engine is the same, nothing is in hand, and the sheet in the window is, byte for byte,
 * the sheet that was left: so `u` after the trip can never put another sheet (the bench's) into
 * the block's window. In every doubt the list is given up and `u` finds what it found before
 * this issue. One record: a trip is over before the next one starts, and a record nobody asked
 * for again is given up at the next trip. Only the trip calls these: a script's own quiet way up
 * and down is as it was. */
static Undo_park undo_trip;          /* on = 1: a list is put aside here */
static void *undo_trip_ctx = NULL;   /* the window it was taken from */
static int undo_trip_lev = -1;       /* ...and the level */
static FILE *undo_trip_sheet = NULL; /* the sheet as it was written when the list went aside */

/* ISSUE 2178 -- `u` SAYS ONE SENTENCE WHEN THE LIST COULD NOT BE KEPT ACROSS THE TRIP. Where the
 * list is given up `u` did nothing and said nothing, and a thing in hand when the trip started
 * was gone without a word. The trip now notes why for the window and the level it leaves from
 * (undo_trip_why, with the two below), and undo_trip_back(), which the trip calls at its end
 * whether a list went aside or not, hands it to the record of issue 2048 (undo_park_gone():
 * xctx->undo_gone and the sheet's name) when the window stands on that level again:
 * undo_park_say() then says it at `u`, in the status line and the Command window, while the
 * list is still empty and the sheet shown is that one. Nothing is said during the trip. The
 * three reasons are UNDO_WHY_TRIP_*, over undo_park_say(). */
static int undo_trip_why = 0;          /* 0: nothing to say; UNDO_WHY_KEPT: a list went aside */
static void *undo_trip_why_ctx = NULL; /* the window the trip left from */
static int undo_trip_why_lev = -1;     /* ...and the level */
/* A NOTE OF A TRIP THAT WAITS WHEN THE NEXT TRIP STARTS IS CARRIED OVER IT. From inside a block
 * every press of Netlist, Run or Recreate is a trip, and the trip's own loads take the waiting
 * note off (undo_park_cleared()): after a second press `u` did nothing and said nothing again.
 * undo_trip_park() keeps the reason and the sheet's name of a note of UNDO_WHY_TRIP_* that
 * waits at that moment (this window, this level, this sheet, the list empty; also while the
 * undo is off, when `u` says nothing); undo_trip_note() puts it back when the trip has nothing
 * newer to say and the list is still empty on that sheet. A trip with a step on the list
 * carries nothing: the list goes aside instead. */
static int undo_trip_carry = 0;               /* the reason of the note that waited; 0: none */
static char undo_trip_carry_cell[PATH_MAX];   /* ...and the sheet it was noted for */

void undo_trip_drop(void)
{
  if(undo_trip_sheet) { fclose(undo_trip_sheet); undo_trip_sheet = NULL; }
  undo_park_free(&undo_trip);
  undo_trip_ctx = NULL;
  undo_trip_lev = -1;
}

/* the undo of the window in front is deleted (undo_park_drop_all()): a list of that window that
 * waits here goes with it (issue 2178: noted as the undo switched during the trip; a window
 * that was closed never asks for the note) */
static void undo_trip_gone(void)
{
  if(undo_trip.on && undo_trip_ctx == (void *)xctx) {
    undo_trip_drop();
    if(undo_trip_why == UNDO_WHY_KEPT) undo_trip_why = UNDO_WHY_TRIP_KIND;
  }
}

/* issue 2178: the trip is over and the list is not the window's again (why: UNDO_WHY_TRIP_*).
 * Noted for `u` only in the window and on the level the trip left from, whatever sheet stands
 * there now; a trip that ended above, or in another window, notes nothing. After the trip's
 * own loads, each of which takes the note of a look off (undo_park_cleared()). */
static void undo_trip_note(int why)
{
  void *ctx = undo_trip_why_ctx;
  int lev = undo_trip_why_lev;
  int carry = undo_trip_carry;

  undo_trip_why = 0;
  undo_trip_why_ctx = NULL;
  undo_trip_why_lev = -1;
  undo_trip_carry = 0;
  if(!xctx || ctx != (void *)xctx || lev != xctx->currsch) return;
  if(why >= UNDO_WHY_TRIP_SHEET) { undo_park_gone(why); return; }
  /* nothing newer to say: the note that waited when this trip started, while it is still true */
  if(why || !carry) return; /* also with the undo off: `u` says nothing while it is off */
  if(xctx->cur_undo_ptr || xctx->head_undo_ptr || xctx->tail_undo_ptr) return;
  if(!xctx->sch[lev] || strcmp(xctx->sch[lev], undo_trip_carry_cell)) return;
  undo_park_gone(carry);
}

/* ISSUE 2118, FOUND WITH ISSUE 2178 -- THE COMPARISON LEAVES THE `lab` ATTRIBUTE OF EVERY WIRE
 * OUT. The netlister writes the net's name into the attributes of the wires (`lab=#net1`:
 * wirecheck(), name_attached_nets(), set_unnamed_net() in netlist.c) and writes it again at
 * every netlist. While something is highlighted in the window (the netlister's own error
 * marks, a probe; ASE-L's entries leave one) every way down names the nets of the sheet it
 * enters (descend_schematic(), src/actions.c), and the way home of a trip is such a way down:
 * the wire the designer drew before the trip came back with that name in it, the sheet was
 * then not byte for byte the sheet that was left, and the undo list was given up at every
 * trip: a wire, File > Save, Netlist, `u` took nothing back. (A netlist with nothing
 * highlighted does not do it; a highlight with no netlist does.) The name is the netlister's,
 * not the designer's, and a step of the list brings its own back, so both sheets
 * undo_trip_back() compares are written without it. ONLY that token of a WIRE, and white
 * space at the end of a wire's attributes (the netlister puts a newline in front of its
 * token; it is taken off the end of any wire's attributes): a wire's place, every other
 * attribute of a wire and every other object are compared as a save writes them, and a
 * difference there gives the list up.
 * AND THE ORDER OF THE WIRES IS NOT COMPARED (found as typed on the user's bench): a save
 * writes joined the wires the window holds split, the read on the way home splits them again
 * and the pieces go to the end of the list, so the wire drawn last, which stood last in the
 * window, came back at another place of the list: the same sheet, another order of its wire
 * records, and the list was given up all the same. Both sheets are written
 * with their wires in one order (undo_trip_wire_cmp(): place, then attributes).
 * Answers a wire's attributes without the token, in storage of its own; NULL for none. */
static char *undo_trip_wire_text(const char *prop)
{
  char *s = NULL;
  size_t n;

  if(!prop || !prop[0]) return NULL;
  my_strdup2(_ALLOC_ID_, &s, strstr(prop, "lab") ? subst_token(prop, "lab", NULL) : prop);
  if(!s) return NULL;
  n = strlen(s);
  while(n > 0 && (s[n - 1] == ' ' || s[n - 1] == '\n' || s[n - 1] == '\t' || s[n - 1] == '\r')) s[--n] = '\0';
  if(!n) my_free(_ALLOC_ID_, &s);
  return s;
}

/* one order for the wires of both sheets: by place, then by the attributes as compared */
static int undo_trip_wire_cmp(const void *a, const void *b)
{
  const xWire *p = (const xWire *)a, *q = (const xWire *)b;

  if(p->x1 != q->x1) return p->x1 < q->x1 ? -1 : 1;
  if(p->y1 != q->y1) return p->y1 < q->y1 ? -1 : 1;
  if(p->x2 != q->x2) return p->x2 < q->x2 ? -1 : 1;
  if(p->y2 != q->y2) return p->y2 < q->y2 ? -1 : 1;
  return strcmp(p->prop_ptr ? p->prop_ptr : "", q->prop_ptr ? q->prop_ptr : "");
}

/* the sheet as a save would write it now, but for the `lab` attribute of its wires and their
 * order (above), in a file of its own; NULL when it cannot be written. The window's wires are
 * not changed: for the length of the write each wire points at its attributes without the
 * token and the wires stand in the one order; before this returns the array is as it was,
 * wire for wire, and each wire has its own string back. */
static FILE *undo_trip_written(void)
{
  FILE *fp = tmpfile();
  char **own = NULL;
  xWire *asis = NULL;
  int i, n;

  if(!fp) return NULL;
  n = xctx->wires;
  if(n > 0) {
    own = my_malloc(_ALLOC_ID_, n * sizeof(char *));
    for(i = 0; i < n; ++i) {
      own[i] = xctx->wire[i].prop_ptr;
      xctx->wire[i].prop_ptr = undo_trip_wire_text(own[i]);
    }
    if(n > 1) {
      asis = my_malloc(_ALLOC_ID_, n * sizeof(xWire));
      memcpy(asis, xctx->wire, n * sizeof(xWire));
      qsort(xctx->wire, n, sizeof(xWire), undo_trip_wire_cmp);
    }
  }
  in_hand_begin();
  write_xschem_file(fp);
  backup_skip_in_hand = 0;
  if(asis) {
    memcpy(xctx->wire, asis, n * sizeof(xWire));
    my_free(_ALLOC_ID_, &asis);
  }
  if(own) {
    for(i = 0; i < n; ++i) {
      if(xctx->wire[i].prop_ptr) my_free(_ALLOC_ID_, &xctx->wire[i].prop_ptr);
      xctx->wire[i].prop_ptr = own[i];
    }
    my_free(_ALLOC_ID_, &own);
  }
  if(ferror(fp) || fflush(fp)) { fclose(fp); return NULL; }
  return fp;
}

/* Returns 1 when the list went aside. */
int undo_trip_park(void)
{
  int lev;
  Undo_park *p = &undo_trip;

  undo_trip_drop();
  undo_trip_why = 0;
  undo_trip_why_ctx = NULL;
  undo_trip_why_lev = -1;
  undo_trip_carry = 0;
  if(!xctx) return 0;
  lev = xctx->currsch;
  if(lev < 0 || lev >= CADMAXHIER) return 0;
  /* issue 2178: a note of an earlier trip that waits on this sheet (its list still empty) is
   * carried over this one (undo_trip_note()). Not the note of a way down and up (issue 2048),
   * which a later look takes off by that issue's own rule. */
  if(xctx->undo_gone >= UNDO_WHY_TRIP_SHEET && xctx->undo_gone <= UNDO_WHY_TRIP_KIND &&
     !xctx->cur_undo_ptr && !xctx->head_undo_ptr && !xctx->tail_undo_ptr &&
     xctx->sch[lev] && xctx->undo_gone_cell[0] && !strcmp(xctx->sch[lev], xctx->undo_gone_cell)) {
    undo_trip_carry = xctx->undo_gone;
    my_strncpy(undo_trip_carry_cell, xctx->undo_gone_cell, S(undo_trip_carry_cell));
  }
  /* issue 2178: a thing in hand does not come back from the trip, with or without a step on the
   * list: `u` says so afterwards. Not with the undo off: `u` says nothing while it is off. */
  undo_trip_why_ctx = xctx;
  undo_trip_why_lev = lev;
  if(!xctx->no_undo && undo_park_in_hand()) undo_trip_why = UNDO_WHY_TRIP_HAND;
  if(xctx->no_undo || xctx->head_undo_ptr <= 0) return 0; /* no step: nothing to keep */
  if(xctx->undo_type == 0 && (!xctx->undo_initialized || !xctx->undo_dirname)) return 0;
  if(xctx->undo_level != lev) return 0; /* the list in the window is not this sheet's (issue 2047) */
  if(undo_park_in_hand()) return 0;     /* what is in hand does not come back with the sheet */
  if(!xctx->sch[lev] || !xctx->sch[lev][0]) return 0;
  if(!(undo_trip_sheet = undo_trip_written())) return 0;
  undo_trip_ctx = xctx;
  undo_trip_lev = lev;
  my_strdup2(_ALLOC_ID_, &p->cell, xctx->sch[lev]);
  p->kind = xctx->undo_type;
  p->cur = xctx->cur_undo_ptr;
  p->head = xctx->head_undo_ptr;
  p->tail = xctx->tail_undo_ptr;
  p->reread = xctx->undo_reread;
  p->cut_cur = xctx->cut_undo_cur;
  if(p->kind == 0) {
    p->dirname = xctx->undo_dirname;
    p->ids = xctx->undo_ids;
    xctx->undo_dirname = NULL;
    xctx->undo_ids = NULL;
    xctx->undo_initialized = 0;
  } else {
    mem_undo_park(&p->slots, &p->slots_init);
  }
  xctx->cur_undo_ptr = xctx->head_undo_ptr = xctx->tail_undo_ptr = 0;
  p->on = 1;
  undo_trip_why = UNDO_WHY_KEPT; /* issue 2178: undo_trip_back() says why, if it does not come back */
  return 1;
}

/* Returns 1 when the list is the window's again. */
int undo_trip_back(void)
{
  int lev, ca, cb, same = 1;
  FILE *now;
  Undo_park *p = &undo_trip;

  /* issue 2178: nothing went aside, or it went with the window's undo: what park noted (a thing
   * in hand) or undo_trip_gone() (the undo switched) */
  if(!p->on || !xctx) { undo_trip_drop(); undo_trip_note(undo_trip_why); return 0; }
  lev = xctx->currsch;
  if(undo_trip_ctx != (void *)xctx || lev != undo_trip_lev || p->kind != xctx->undo_type || xctx->no_undo ||
     !xctx->sch[lev] || !p->cell || strcmp(p->cell, xctx->sch[lev]) || !undo_trip_sheet ||
     undo_park_in_hand() || !(now = undo_trip_written())) {
    int why = (p->kind != xctx->undo_type || xctx->no_undo) ? UNDO_WHY_TRIP_KIND : UNDO_WHY_TRIP_SHEET;
    undo_trip_drop();
    undo_trip_note(why); /* issue 2178 */
    return 0;
  }
  rewind(now);
  rewind(undo_trip_sheet);
  do {
    ca = fgetc(now);
    cb = fgetc(undo_trip_sheet);
    if(ca != cb) { same = 0; break; }
  } while(ca != EOF);
  fclose(now);
  if(!same) { undo_trip_drop(); undo_trip_note(UNDO_WHY_TRIP_SHEET); return 0; }
  /* what the window holds now is the list of the trip's own loads: given up; the storage put
   * aside is the window's again with its three numbers, as undo_park_back() gives a list back */
  undo_park_keep = 1;
  if(p->kind == 0) {
    delete_undo();
    xctx->undo_dirname = p->dirname;
    xctx->undo_ids = p->ids;
    p->dirname = NULL;
    p->ids = NULL;
    xctx->undo_initialized = 1;
  } else {
    mem_undo_unpark(&p->slots, p->slots_init);
  }
  undo_park_keep = 0;
  xctx->cur_undo_ptr = p->cur;
  xctx->head_undo_ptr = p->head;
  xctx->tail_undo_ptr = p->tail;
  xctx->undo_reread = p->reread;
  xctx->cut_undo_cur = p->cut_cur;
  xctx->gest_undo_kind = 0; /* a gesture's note is of a list that is not this one */
  xctx->wire_run_n = xctx->wire_run_top = 0;
  xctx->wire_run_x[0] = xctx->nl_x1; xctx->wire_run_y[0] = xctx->nl_y1;
  xctx->wire_run_cur = xctx->cur_undo_ptr; xctx->wire_run_head = xctx->head_undo_ptr;
  xctx->undo_level = lev;
  xctx->undo_gone = 0; /* issue 2048: the list is there: nothing to say about an empty one */
  op_values_undo_cleared();
  p->on = 0;
  undo_trip_drop();
  undo_trip_note(0); /* issue 2178: the list is the window's again: nothing to say */
  return 1;
}

/* given a 'symname' component instantiation in a LCC schematic instance
 * get the type attribute from symbol global properties.
 * first look in already loaded symbols else inspect symbol file
 * do not load all symname data, just get the type
 * return symbol type in type pointer or "" if no type or no symbol found
 * if pintable given (!=NULL) hash all symbol pins
 * if embed_fd is not NULL read symbol from embedded '[...]' tags using embed_fd file pointer */
void get_sym_type(const char *symname, char **type,
                         Int_hashtable *pintable, FILE *embed_fd, int *sym_n_pins)
{
  int i, c, n = 0;
  char name[PATH_MAX];
  FILE *fd;
  char tag[1];
  int found = 0;
  if(!strcmp(xctx->file_version,"1.0")) {
    my_strncpy(name, abs_sym_path(symname, ".sym"), S(name));
  } else {
    my_strncpy(name, abs_sym_path(symname, ""), S(name));
  }
  found=0;
  if(dep_collect_on) dep_collect_asked = 1; /* issue 2176 */
  /* first look in already loaded symbols in xctx->sym[] array... */
  for(i=0;i<xctx->symbols; ++i) {
    if(xctx->x_strcmp(symname, xctx->sym[i].name) == 0) {
      my_strdup2(_ALLOC_ID_, type, xctx->sym[i].type);
      found = 1;
      break;
    }
  }
  /* hash pins to get LCC schematic have same order as corresponding symbol */
  if(found && pintable) {
    *sym_n_pins = xctx->sym[i].rects[PINLAYER];
    for (c = 0; c < xctx->sym[i].rects[PINLAYER]; ++c) {
      int_hash_lookup(pintable, get_tok_value(xctx->sym[i].rect[PINLAYER][c].prop_ptr, "name", 0), c, XINSERT);
    }
  }
  if( !found ) {
    dbg(1, "get_sym_type(): open file %s, pintable %s\n",name, pintable ? "set" : "<NULL>");
    /* ... if not found open file and look for 'type' into the global attributes. */

    if(embed_fd) fd = embed_fd;
    else {
      fd=my_fopen(name,fopen_read_mode);
      if(dep_collect_on) sym_dep_note(symname, name, fd); /* issue 2176 */
    }

    if(fd==NULL) {
      dbg(1, "get_sym_type(): Symbol not found: %s\n",name);
      my_strdup2(_ALLOC_ID_, type, "");
    } else {
      char *globalprop=NULL;
      int fscan_ret;
      xRect rect;

      rect.prop_ptr = NULL;
      while(1) {
        if(fscanf(fd," %c",tag)==EOF) break;
        if(embed_fd && tag[0] == ']') break;
        switch(tag[0]) {
          case 'G':
            load_ascii_string(&globalprop,fd);
            if(!found) {
              my_strdup2(_ALLOC_ID_, type, get_tok_value(globalprop, "type", 0));
            }
            break;
          case 'K':
            load_ascii_string(&globalprop,fd);
            my_strdup2(_ALLOC_ID_, type, get_tok_value(globalprop, "type", 0));
            if(type[0]) found = 1;
            break;
          case 'B':
           fscan_ret = fscanf(fd, "%d",&c);
           if(fscan_ret != 1 || c <0 || c>=cadlayers) {
             fprintf(errfp,"get_sym_type(): box layer wrong or missing or > defined cadlayers, "
                           "ignoring, increase cadlayers\n");
             ungetc(tag[0], fd);
             read_record(tag[0], fd, 1);
           }
           fscan_ret = fscanf(fd, "%lf %lf %lf %lf ",&rect.x1, &rect.y1, &rect.x2, &rect.y2);
           if(fscan_ret < 4) dbg(0, "Warning: missing fields in 'B' line\n");
           load_ascii_string( &rect.prop_ptr, fd);
           dbg(1, "get_sym_type(): %s rect.prop_ptr=%s\n", symname, rect.prop_ptr);
           if (pintable && c == PINLAYER) {
             /* hash pins to get LCC schematic have same order as corresponding symbol */
             int_hash_lookup(pintable, get_tok_value(rect.prop_ptr, "name", 0), n++, XINSERT);
             /* dbg(1, "get_sym_type() : hashing %s\n", get_tok_value(rect.prop_ptr, "name", 0));*/
             ++(*sym_n_pins);
           }
           break;
          default:
            if( tag[0] == '{' ) ungetc(tag[0], fd);
            read_record(tag[0], fd, 1);
            break;
        }
        read_line(fd, 0); /* discard any remaining characters till (but not including) newline */
      }
      my_free(_ALLOC_ID_, &globalprop);
      my_free(_ALLOC_ID_, &rect.prop_ptr);
      if(!embed_fd) fclose(fd);
    }
  }
  dbg(1, "get_sym_type(): symbol=%s --> type=%s\n", symname, *type);
}


/* given a .sch file used as instance in LCC schematics, order its pin
 * as in corresponding .sym file if it exists */
static void align_sch_pins_with_sym(const char *name, int pos)
{
  char symname[PATH_MAX];
  char *symtype = NULL;
  const char *pinname;
  int i, fail = 0, sym_n_pins=0;
  Int_hashtable pintable = {NULL, 0};

  if (sch_placed_as_symbol(name)) { /* issue 2151: the one test, netlist_reread_changed_symbols() makes it too */
    my_strncpy(symname, add_ext(name, ".sym"), S(symname));
    int_hash_init(&pintable, HASHSIZE);
    /* hash all symbol pins with their position into pintable hash*/
    get_sym_type(symname, &symtype, &pintable, NULL, &sym_n_pins);
    if(symtype[0]) { /* found a .sym for current .sch LCC instance */
      xRect *rect = NULL;
      if (sym_n_pins!=xctx->sym[pos].rects[PINLAYER]) {
        dbg(0, " align_sch_pins_with_sym(): warning: number of pins mismatch between %s and %s\n",
          name, symname);
        fail = 1;
      }
      rect = (xRect *) my_malloc(_ALLOC_ID_, sizeof(xRect) * sym_n_pins);
      dbg(1, "align_sch_pins_with_sym(): symbol: %s\n", symname);
      for(i=0; i < xctx->sym[pos].rects[PINLAYER]; ++i) {
        Int_hashentry *entry;
        pinname = get_tok_value(xctx->sym[pos].rect[PINLAYER][i].prop_ptr, "name", 0);
        entry = int_hash_lookup(&pintable, pinname, 0 , XLOOKUP);
        if(!entry) {
          dbg(0, " align_sch_pins_with_sym(): warning: pin mismatch between %s and %s : %s\n",
            name, symname, pinname);
          fail = 1;
          break;
        }
        rect[entry->value] = xctx->sym[pos].rect[PINLAYER][i]; /* rect[] is the pin array ordered as in symbol */
        dbg(1, "align_sch_pins_with_sym(): i=%d, pin name=%s entry->value=%d\n", i, pinname, entry->value);
      }
      if(!fail) {
        /* copy rect[] ordererd array to LCC schematic instance */
        for(i=0; i < xctx->sym[pos].rects[PINLAYER]; ++i) {
          xctx->sym[pos].rect[PINLAYER][i] = rect[i];
        }
      }
      my_free(_ALLOC_ID_, &rect);
    }
    int_hash_free(&pintable);
    my_free(_ALLOC_ID_, &symtype);
  }
}

/* replace i/o/iopin instances of LCC schematics with symbol pins (boxes on PINLAYER layer) */
static void add_pinlayer_boxes(int *lastr, xRect **bb,
                 const char *symtype, char *prop_ptr, double i_x0, double i_y0)
{
  int i;
  size_t save;
  const char *label;
  char *pin_label = NULL;

  i = lastr[PINLAYER];
  my_realloc(_ALLOC_ID_, &bb[PINLAYER], (i + 1) * sizeof(xRect));
  bb[PINLAYER][i].x1 = i_x0 - 2.5; bb[PINLAYER][i].x2 = i_x0 + 2.5;
  bb[PINLAYER][i].y1 = i_y0 - 2.5; bb[PINLAYER][i].y2 = i_y0 + 2.5;
  RECTORDER(bb[PINLAYER][i].x1, bb[PINLAYER][i].y1, bb[PINLAYER][i].x2, bb[PINLAYER][i].y2);
  bb[PINLAYER][i].prop_ptr = NULL;
  label = get_tok_value(prop_ptr, "lab", 0);
  /* get_tok_value() returns "" for an absent lab, and an UNQUOTED empty value makes
   * get_tok_value() read the following " dir=in" as the NAME -- so a schematic pin with
   * no lab= produced a synthesised symbol pin with no `dir` at all. Measured on the LCC
   * path (a .sch instantiated directly as a symbol): pinlist reported name=<<dir=in>>,
   * dir=<<>>. Emit the quoted empty form instead; the +30 slack below covers the two
   * extra characters. A WHITESPACE-only lab is blank to the tokenizer too -- a pin
   * written lab=" " measured the same lost dir -- so the test is str_is_blank(),
   * not label[0]. Issue 0183. */
  if(str_is_blank(label)) label = "\"\"";
  save = strlen(label)+30;
  pin_label = my_malloc(_ALLOC_ID_, save);
  pin_label[0] = '\0';
  if (!strcmp(symtype, "ipin")) {
    my_snprintf(pin_label, save, "name=%s dir=in ", label);
  } else if (!strcmp(symtype, "opin")) {
    my_snprintf(pin_label, save, "name=%s dir=out ", label);
  } else if (!strcmp(symtype, "iopin")) {
    my_snprintf(pin_label, save, "name=%s dir=inout ", label);
  }
  my_strdup(_ALLOC_ID_, &bb[PINLAYER][i].prop_ptr, pin_label);
  bb[PINLAYER][i].flags = 0;
  bb[PINLAYER][i].extraptr = 0;
  bb[PINLAYER][i].dash = 0;
  bb[PINLAYER][i].ellipse_a =  bb[PINLAYER][i].ellipse_b = -1;
  bb[PINLAYER][i].sel = 0;
  bb[PINLAYER][i].fill = 1;
  /* ISSUE 1342 IS THE `op-wcard` BRANCH'S NUMBER, not this tree's (1342 here is an
   * unrelated simcaps defect); the batch and its issue files live on that branch. The
   * long note at the top of src/psprint.c's PS_LW_MAX block says how to read them.
   *
   * THE SOURCE OF THE GARBAGE IN THE PostScript BACK END. my_realloc() does
   * not zero, and this synthesised LCC pin rect set every other field of the xRect and
   * left `bus` and `id` holding whatever the heap had. `bus` is not cosmetic: every
   * drawing back end turns it into a LINE WIDTH -- psprint.c's ps_filledrect() computes
   * `width = bus * xctx->mooz` and hands it to set_lw() -- so an LCC symbol emitted e.g.
   * `9.78375e+160 setlinewidth`, which is past the single-precision ceiling PostScript
   * reals have and kills the whole ps2pdf run with /limitcheck. Measured on the shipped
   * xschem_library/examples/0_examples_top.sch: 99 pages and 305 links in the .ps, TEN
   * pages and 67 links in the .pdf. Confirmed as the origin with
   * `valgrind --track-origins=yes`, which names this very my_realloc.
   * `id` is 0 = never stamped (xschem.h), the value gfx_register() would give a rect
   * that is not part of a user-editable object set. */
  bb[PINLAYER][i].bus = 0.0;
  bb[PINLAYER][i].id = 0;
  /* add to symbol pins remaining attributes from schematic pins, except name= and lab= */
  my_strdup(_ALLOC_ID_, &pin_label, get_sym_template(prop_ptr, "lab"));   /* remove name=...  and lab=... */
  my_strcat(_ALLOC_ID_, &bb[PINLAYER][i].prop_ptr, pin_label);
  my_free(_ALLOC_ID_, &pin_label);
  lastr[PINLAYER]++;
}

static void use_lcc_pins(int level, char *symtype, char (*filename)[PATH_MAX])
{
  if(level == 0) {
    if (!strcmp(symtype, "ipin")) {
       my_snprintf(*filename, S(*filename), "%s/%s", tclgetvar("XSCHEM_SHAREDIR"), "systemlib/ipin_lcc_top.sym");
    } else if (!strcmp(symtype, "opin")) {
       my_snprintf(*filename, S(*filename), "%s/%s", tclgetvar("XSCHEM_SHAREDIR"), "systemlib/opin_lcc_top.sym");
    } else if (!strcmp(symtype, "iopin")) {
       my_snprintf(*filename, S(*filename), "%s/%s", tclgetvar("XSCHEM_SHAREDIR"), "systemlib/iopin_lcc_top.sym");
    }
  } else {
    if (!strcmp(symtype, "ipin")) {
       my_snprintf(*filename, S(*filename), "%s/%s", tclgetvar("XSCHEM_SHAREDIR"), "systemlib/ipin_lcc.sym");
    } else if (!strcmp(symtype, "opin")) {
       my_snprintf(*filename, S(*filename), "%s/%s", tclgetvar("XSCHEM_SHAREDIR"), "systemlib/opin_lcc.sym");
    } else if (!strcmp(symtype, "iopin")) {
       my_snprintf(*filename, S(*filename), "%s/%s", tclgetvar("XSCHEM_SHAREDIR"), "systemlib/iopin_lcc.sym");
    }
  }
}

static void calc_symbol_bbox(int pos)
{
  int c, i, count = 0;
  xRect boundbox, tmp;

  boundbox.x1 = boundbox.x2 = boundbox.y1 = boundbox.y2 = 0;
  for(c=0;c<cadlayers; ++c)
  {
   for(i=0;i<xctx->sym[pos].lines[c]; ++i)
   {
    ++count;
    tmp.x1=xctx->sym[pos].line[c][i].x1;tmp.y1=xctx->sym[pos].line[c][i].y1;
    tmp.x2=xctx->sym[pos].line[c][i].x2;tmp.y2=xctx->sym[pos].line[c][i].y2;
    updatebbox(count,&boundbox,&tmp);
    dbg(2, "calc_symbol_bbox(): line[%d][%d]: %g %g %g %g\n",
			c, i, tmp.x1,tmp.y1,tmp.x2,tmp.y2);
   }
   for(i=0;i<xctx->sym[pos].arcs[c]; ++i)
   {
    ++count;
    arc_bbox(xctx->sym[pos].arc[c][i].x, xctx->sym[pos].arc[c][i].y, xctx->sym[pos].arc[c][i].r,
             xctx->sym[pos].arc[c][i].a, xctx->sym[pos].arc[c][i].b,
             &tmp.x1, &tmp.y1, &tmp.x2, &tmp.y2);
    /* printf("arc bbox: %g %g %g %g\n", tmp.x1, tmp.y1, tmp.x2, tmp.y2); */
    updatebbox(count,&boundbox,&tmp);
   }
   for(i=0;i<xctx->sym[pos].rects[c]; ++i)
   {
    ++count;
    tmp.x1=xctx->sym[pos].rect[c][i].x1;tmp.y1=xctx->sym[pos].rect[c][i].y1;
    tmp.x2=xctx->sym[pos].rect[c][i].x2;tmp.y2=xctx->sym[pos].rect[c][i].y2;
    updatebbox(count,&boundbox,&tmp);
   }
   for(i=0;i<xctx->sym[pos].polygons[c]; ++i)
   {
     double x1=0., y1=0., x2=0., y2=0.;
     int k;
     ++count;
     for(k=0; k<xctx->sym[pos].poly[c][i].points; ++k) {
       /*fprintf(errfp, "  poly: point %d: %.16g %.16g\n", k, pp[c][i].x[k], pp[c][i].y[k]); */
       if(k==0 || xctx->sym[pos].poly[c][i].x[k] < x1) x1 = xctx->sym[pos].poly[c][i].x[k];
       if(k==0 || xctx->sym[pos].poly[c][i].y[k] < y1) y1 = xctx->sym[pos].poly[c][i].y[k];
       if(k==0 || xctx->sym[pos].poly[c][i].x[k] > x2) x2 = xctx->sym[pos].poly[c][i].x[k];
       if(k==0 || xctx->sym[pos].poly[c][i].y[k] > y2) y2 = xctx->sym[pos].poly[c][i].y[k];
     }
     tmp.x1=x1;tmp.y1=y1;tmp.x2=x2;tmp.y2=y2;
     updatebbox(count,&boundbox,&tmp);
   }
  }
/*
*   do not include symbol text in bounding box, since text length
*   is variable from one instance to another due to '@' variable expansions
*
*   for(i=0;i<lastt; ++i)
*   {
*    int tmp;
*    count++;
*    rot=tt[i].rot;flip=tt[i].flip;
*    estr = my_expand(get_text_floater(i), tclgetintvar("tabstop"));
*    text_bbox(estr, tt[i].xscale, tt[i].yscale, rot, flip,
*    tt[i].x0, tt[i].y0, &rx1,&ry1,&rx2,&ry2, &dtmp);
*    my_free(_ALLOC_ID_, &estr);
*    tmp.x1=rx1;tmp.y1=ry1;tmp.x2=rx2;tmp.y2=ry2;
*    updatebbox(count,&boundbox,&tmp);
*  }
*/
  xctx->sym[pos].minx = boundbox.x1;
  xctx->sym[pos].maxx = boundbox.x2;
  xctx->sym[pos].miny = boundbox.y1;
  xctx->sym[pos].maxy = boundbox.y2;
}

/* return 1 if http or https url
 * return 0 otherwise
 */
int is_from_web(const char *f)
{
  int res = 0;
  if(strstr(f, "http://") == f || strstr(f, "https://") == f) res = 1;
  dbg(1, "is_from_web(%s) = %d\n", f, res);
  return res;
}


/* load_sym_def(): load a symbol definition looking up 'name' in the search paths.
 * if 'embed_fd' FILE pointer is given read from there instead of searching 'name'
 * Global (or static global) variables used:
 * cadlayers
 * errfp
 * xctx->file_version
 * xctx->sym
 * xctx->symbols
 * has_x
 */
int load_sym_def(const char *name, FILE *embed_fd)
{
  static int recursion_counter=0; /* safe to keep even with multiple schematics, operation not interruptable */
  Lcc *lcc; /* size = level */
  FILE *fd_tmp;
  short rot,flip;
  double angle;
  double rx1,ry1,rx2,ry2;
  int incremented_level=0;
  int level = 0;
  int max_level, fscan_ret;
#ifdef __unix__
  long filepos;
#else
  __int3264 filepos;
#endif
  char sympath[PATH_MAX];
  int i,c, k, poly_points;
  char ch = 0, *aux_ptr=NULL;
  char *prop_ptr=NULL, *symtype=NULL;
  double inst_x0, inst_y0;
  short inst_rot, inst_flip;
  char *symname = NULL;
  char tag[1];
  int *lastl = my_malloc(_ALLOC_ID_, cadlayers * sizeof(lastl));
  int *lastr = my_malloc(_ALLOC_ID_, cadlayers * sizeof(int));
  int *lastp = my_malloc(_ALLOC_ID_, cadlayers * sizeof(int));
  int *lasta = my_malloc(_ALLOC_ID_, cadlayers * sizeof(int));
  int lastt;
  xLine tmpline, **ll = my_malloc(_ALLOC_ID_, cadlayers * sizeof(xLine *));
  xRect tmprect, **bb = my_malloc(_ALLOC_ID_, cadlayers * sizeof(xRect *));
  xPoly tmppoly, **pp = my_malloc(_ALLOC_ID_, cadlayers * sizeof(xPoly *));
  xArc tmparc, **aa = my_malloc(_ALLOC_ID_, cadlayers * sizeof(xArc *));
  xText tmptext, *tt;
  int endfile;
  char *skip_line;
  const char *attr, *fill_ptr;
  xSymbol * symbol;
  int symbols, sym_n_pins=0, generator;
  char *transl_name = NULL;
  char *translated_cmd = NULL;
  int is_floater = 0;
  struct stat symstat;  /* issue 2151 */
  int file_read = 0;    /* 1: a file of its own was read; -1: it was looked for and is not there */
  char *file_path = NULL;
  Sym_dep *dep_outer = dep_collect; /* issue 2176: the notes of an enclosing load, kept aside */
  int dep_outer_n = dep_collect_n, dep_outer_on = dep_collect_on, dep_outer_asked = dep_collect_asked;

  if(!name) {
    dbg(0, "l_s_d(): Warning: name parameter set to NULL, returning with no action\n");
    return 0;
  }
  dep_collect = NULL; /* issue 2176: get_sym_type() notes the files it looks at from here on */
  dep_collect_n = 0;
  dep_collect_on = 1;
  dep_collect_asked = 0;
  sympath[0] = '\0'; /* set to empty */
  check_symbol_storage();
  symbol = xctx->sym;
  symbols = xctx->symbols;
  dbg(1, "l_s_d(): recursion_counter=%d, name=%s\n", recursion_counter, name);
  recursion_counter++;
  lcc=NULL;
  my_realloc(_ALLOC_ID_, &lcc, (level + 1) * sizeof(Lcc));
  max_level = level + 1;
  my_strdup2(_ALLOC_ID_, &transl_name, tcl_hook2(name));
  dbg(1, "l_s_d(): transl_name=%s\n", transl_name);
  generator = is_generator(transl_name);
  if(generator) {
    translated_cmd = get_generator_command(transl_name);
    dbg(1, "l_s_d(): generator: transl_name=|%s|\n", transl_name);
    dbg(1, "l_s_d(): generator: translated_cmd=|%s|\n", translated_cmd);
    if(translated_cmd) {
      lcc[level].fd = popen(translated_cmd, "r"); /* execute ss="/path/to/xxx par1 par2 ..." and pipe in the stdout */
    } else {
      lcc[level].fd = NULL;
    }
    my_free(_ALLOC_ID_, &translated_cmd);
  } else if(!embed_fd) { /* regular symbol: open file */
    if(!strcmp(xctx->file_version,"1.0")) {
      my_strncpy(sympath, abs_sym_path(transl_name, ".sym"), S(sympath));
    } else {
      my_strncpy(sympath, abs_sym_path(transl_name, ""), S(sympath));
    }
    if((lcc[level].fd=my_fopen(sympath,fopen_read_mode))==NULL) {
      /* not found: try web URL */
      if(is_from_web(xctx->current_dirname)) {
        my_snprintf(sympath, S(sympath), "%s/%s", xschem_web_dirname, get_cell_w_ext(transl_name, 0));
        if((lcc[level].fd=my_fopen(sympath,fopen_read_mode))==NULL) {
          /* not already cached in .../xschem_web_xxxxx/ so download */
          tcl_call("try_download_url", xctx->current_dirname, transl_name, NULL);
        }
        lcc[level].fd=my_fopen(sympath,fopen_read_mode);
      } else {
        file_read = -1; /* issue 2151: noted as not there, so that a file saved there later is seen */
      }
    }
#ifdef __unix__
    else if(!fstat(fileno(lcc[level].fd), &symstat)) /* issue 2151: the file that was opened, whatever */
#else                                               /* the name holds by now */
    else if(!stat(sympath, &symstat))
#endif
    {
      file_read = 1; /* which file this is, for netlist_reread_changed_symbols() above */
    }
    if(file_read == 1) my_strdup2(_ALLOC_ID_, &file_path, sympath); /* (sympath is reused below) */
    dbg(1, "l_s_d(): fopen1(%s), level=%d, fd=%p\n",sympath, level, lcc[level].fd);
  } else { /* embedded symbol (defined after instantiation within [...] ) */
    dbg(1, "l_s_d(): getting embed_fd, level=%d\n", level);
    lcc[level].fd = embed_fd;
  }
  if(lcc[level].fd==NULL) {
    /* issue warning only on top level symbol loading */
    if(recursion_counter == 1) dbg(0, "l_s_d(): Symbol not found: %s\n", transl_name);
    my_snprintf(sympath, S(sympath), "%s/%s", tclgetvar("XSCHEM_SHAREDIR"), "systemlib/missing.sym");
    if((lcc[level].fd=my_fopen(sympath, fopen_read_mode))==NULL)
    {
     fprintf(errfp, "l_s_d(): systemlib/missing.sym missing, I give up\n");
     tcleval("exit");
    }
  }
  endfile=0;
  /* initialize data for loading a new symbol */
  for(c=0;c<cadlayers; ++c)
  {
   lasta[c] = lastl[c] = lastr[c] = lastp[c] = 0;
   ll[c] = NULL; bb[c] = NULL; pp[c] = NULL; aa[c] = NULL;
  }
  lastt=0;
  tt=NULL;
  symbol[symbols].prop_ptr = NULL;
  symbol[symbols].type = NULL;
  symbol[symbols].templ = NULL;
  symbol[symbols].parent_prop_ptr = NULL;
  symbol[symbols].base_name=NULL;
  symbol[symbols].name=NULL;
  symbol[symbols].file_path = file_path; /* issue 2151: the symbol's record owns the string from here */
  if(file_read != 1) memset(&symstat, 0, sizeof(symstat));
  symbol[symbols].file_st = symstat;
  symbol[symbols].file_nsec = file_read == 1 ? backup_stat_nsec(&symstat) : file_read; /* -1: was not there */
  symbol[symbols].dep = NULL; /* issue 2176: filled when the file is read through */
  symbol[symbols].deps = 0;
  symbol[symbols].hangs = 0;

  symbol[symbols].line=my_calloc(_ALLOC_ID_, cadlayers, sizeof(xLine *));
  symbol[symbols].poly=my_calloc(_ALLOC_ID_, cadlayers, sizeof(xPoly *));
  symbol[symbols].arc=my_calloc(_ALLOC_ID_, cadlayers, sizeof(xArc *));
  symbol[symbols].rect=my_calloc(_ALLOC_ID_, cadlayers, sizeof(xRect *));
  symbol[symbols].lines=my_calloc(_ALLOC_ID_, cadlayers, sizeof(int));
  symbol[symbols].rects=my_calloc(_ALLOC_ID_, cadlayers, sizeof(int));
  symbol[symbols].arcs=my_calloc(_ALLOC_ID_, cadlayers, sizeof(int));
  symbol[symbols].polygons=my_calloc(_ALLOC_ID_, cadlayers, sizeof(int));

  my_strdup2(_ALLOC_ID_, &symbol[symbols].name,transl_name);
  /* read symbol from file */
  while(1)
  {
    if(endfile && embed_fd && level == 0) break; /* ']' line encountered --> exit */
    if(fscanf(lcc[level].fd," %c",tag)==EOF) {
      if (level) {
          dbg(1, "l_s_d(): fclose1, level=%d, fd=%p\n", level, lcc[level].fd);
          if(generator) pclose(lcc[level].fd);
          else fclose(lcc[level].fd);
          my_free(_ALLOC_ID_, &lcc[level].prop_ptr);
          my_free(_ALLOC_ID_, &lcc[level].symname);
          --level;
          continue;
      } else break;
    }
    if(endfile) { /* endfile due to max hierarchy: throw away rest of file and do the above '--level' cleanups */
      read_record(tag[0], lcc[level].fd, 0);
      continue;
    }
    incremented_level = 0;
    switch(tag[0]) /* first character of line defines type of object */
    {
      case 'v':
        load_ascii_string(&aux_ptr, lcc[level].fd);
        break;
      case '#':
        read_line(lcc[level].fd, 1);
        break;
      case 'E':
        load_ascii_string(&aux_ptr, lcc[level].fd);
        break;
      case 'V':
        load_ascii_string(&aux_ptr, lcc[level].fd);
        break;
      case 'F':
        load_ascii_string(&aux_ptr, lcc[level].fd);
        break;
      case 'S':
        load_ascii_string(&aux_ptr, lcc[level].fd);
        break;
      case 'K': /* 1.2 file format: symbol attributes for schematics placed as symbols */
        if (level==0) {
          load_ascii_string(&symbol[symbols].prop_ptr, lcc[level].fd);
          dbg(1, "load_sym_def: K prop=\n%s\n", symbol[symbols].prop_ptr);
          if(!symbol[symbols].prop_ptr) break;
          set_sym_flags(& symbol[symbols]);
        }
        else {
          load_ascii_string(&aux_ptr, lcc[level].fd);
        }
        break;
      case 'G': /* .sym files or pre-1.2 symbol attributes for schematics placed as symbols */
        if (level==0 && !symbol[symbols].prop_ptr) {
          load_ascii_string(&symbol[symbols].prop_ptr, lcc[level].fd);
          if(!symbol[symbols].prop_ptr) break;
          set_sym_flags(& symbol[symbols]);
        }
        else {
          load_ascii_string(&aux_ptr, lcc[level].fd);
        }
        break;
      case 'L':
        fscan_ret = fscanf(lcc[level].fd, "%d",&c);
        if(fscan_ret != 1 || c < 0 || c>=cadlayers) {
          fprintf(errfp,"l_s_d(): WARNING: wrong or missing line layer\n");
          read_line(lcc[level].fd, 0);
          continue;
        }

        if(fscanf(lcc[level].fd, "%lf %lf %lf %lf ",&tmpline.x1, &tmpline.y1,
           &tmpline.x2, &tmpline.y2) < 4 ) {
          fprintf(errfp,"l_s_d(): WARNING:  missing fields for LINE object, ignoring\n");
          read_line(lcc[level].fd, 0);
          continue;
        }
        tmpline.prop_ptr = NULL;
        load_ascii_string(&tmpline.prop_ptr, lcc[level].fd);

        if( !strboolcmp(get_tok_value(tmpline.prop_ptr, "symbol_ignore", 0), "true")) {
          my_free(_ALLOC_ID_, &tmpline.prop_ptr);
          continue;
        }

        i=lastl[c];
        my_realloc(_ALLOC_ID_, &ll[c],(i+1)*sizeof(xLine));

        ll[c][i].x1 = tmpline.x1;
        ll[c][i].y1 = tmpline.y1;
        ll[c][i].x2 = tmpline.x2;
        ll[c][i].y2 = tmpline.y2;
        ll[c][i].prop_ptr = tmpline.prop_ptr;

        if (level>0) {
          rot = lcc[level].rot; flip = lcc[level].flip;
          ROTATION(rot, flip, 0.0, 0.0, ll[c][i].x1, ll[c][i].y1, rx1, ry1);
          ROTATION(rot, flip, 0.0, 0.0, ll[c][i].x2, ll[c][i].y2, rx2, ry2);
          ll[c][i].x1 = lcc[level].x0 + rx1;  ll[c][i].y1 = lcc[level].y0 + ry1;
          ll[c][i].x2 = lcc[level].x0 + rx2;  ll[c][i].y2 = lcc[level].y0 + ry2;
        }
        ORDER(ll[c][i].x1, ll[c][i].y1, ll[c][i].x2, ll[c][i].y2);
        dbg(2, "l_s_d(): loaded line: ptr=%lx\n", (unsigned long)ll[c]);
        ll[c][i].bus = get_attr_val(get_tok_value(ll[c][i].prop_ptr,"bus", 0));
        attr = get_tok_value(ll[c][i].prop_ptr,"dash", 0);
        if( strcmp(attr, "") ) {
          int d = atoi(attr);
          ll[c][i].dash = (short)(d >= 0 ? d : 0);
        } else
          ll[c][i].dash = 0;
        ll[c][i].sel = 0;
        lastl[c]++;
        break;
      case 'P':
        if(fscanf(lcc[level].fd, "%d %d",&c, &poly_points) < 2 ) {
          fprintf(errfp,"l_s_d(): WARNING: missing fields for POLYGON object, ignoring\n");
          read_line(lcc[level].fd, 0);
          continue;
        }
        if(c < 0 || c>=cadlayers) {
          fprintf(errfp,"l_s_d(): WARNING: wrong polygon layer\n");
          read_line(lcc[level].fd, 0);
          continue;
        }

        tmppoly.x = my_calloc(_ALLOC_ID_, poly_points, sizeof(double));
        tmppoly.y = my_calloc(_ALLOC_ID_, poly_points, sizeof(double));
        tmppoly.selected_point = my_calloc(_ALLOC_ID_, poly_points, sizeof(unsigned short));
        tmppoly.points = poly_points;
        for(k=0;k<poly_points; ++k) {
          if(fscanf(lcc[level].fd, "%lf %lf ",&(tmppoly.x[k]), &(tmppoly.y[k]) ) < 2 ) {
            fprintf(errfp,"l_s_d(): WARNING: missing fields for POLYGON object\n");
          }
          if (level>0) {
            rot = lcc[level].rot; flip = lcc[level].flip;
            ROTATION(rot, flip, 0.0, 0.0, tmppoly.x[k], tmppoly.y[k], rx1, ry1);
            tmppoly.x[k] = lcc[level].x0 + rx1;  tmppoly.y[k] = lcc[level].y0 + ry1;
          }
        }

        tmppoly.prop_ptr=NULL;
        load_ascii_string( &tmppoly.prop_ptr, lcc[level].fd);

        if( !strboolcmp(get_tok_value(tmppoly.prop_ptr, "symbol_ignore", 0), "true")) {
          my_free(_ALLOC_ID_, &tmppoly.prop_ptr);
          my_free(_ALLOC_ID_, &tmppoly.x);
          my_free(_ALLOC_ID_, &tmppoly.y);
          my_free(_ALLOC_ID_, &tmppoly.selected_point);
          continue;
        }

        i=lastp[c];
        my_realloc(_ALLOC_ID_, &pp[c],(i+1)*sizeof(xPoly));

        pp[c][i].x = tmppoly.x;
        pp[c][i].y = tmppoly.y;
        pp[c][i].selected_point = tmppoly.selected_point;
        pp[c][i].prop_ptr = tmppoly.prop_ptr;
        pp[c][i].points = poly_points;

        fill_ptr = get_tok_value(pp[c][i].prop_ptr,"fill",0);
        if( !strcmp(fill_ptr, "full") )
          pp[c][i].fill = 2; /* bit 1: solid fill (not stippled) */
        else if( !strboolcmp(fill_ptr, "true") )
          pp[c][i].fill = 1;
        else
          pp[c][i].fill = 0;

        attr = get_tok_value(pp[c][i].prop_ptr,"dash", 0);
        if( strcmp(attr, "") ) {
          int d = atoi(attr);
          pp[c][i].dash = (short)(d >= 0 ? d : 0);
        } else
          pp[c][i].dash = 0;

        pp[c][i].sel = 0;
        pp[c][i].bus = get_attr_val(get_tok_value(pp[c][i].prop_ptr,"bus", 0));
        dbg(2, "l_s_d(): loaded polygon: ptr=%lx\n", (unsigned long)pp[c]);
        lastp[c]++;
        break;
      case 'A':
        fscan_ret = fscanf(lcc[level].fd, "%d",&c);
        if(fscan_ret != 1 || c < 0 || c>=cadlayers) {
          fprintf(errfp,"l_s_d(): Wrong or missing arc layer\n");
          read_line(lcc[level].fd, 0);
          continue;
        }

        if( fscanf(lcc[level].fd, "%lf %lf %lf %lf %lf ",&tmparc.x, &tmparc.y,
           &tmparc.r, &tmparc.a, &tmparc.b) < 5 ) {
          fprintf(errfp,"l_s_d(): WARNING: missing fields for ARC object, ignoring\n");
          read_line(lcc[level].fd, 0);
          continue;
        }
        tmparc.prop_ptr = NULL;
        load_ascii_string( &tmparc.prop_ptr, lcc[level].fd);

        if( !strboolcmp(get_tok_value(tmparc.prop_ptr, "symbol_ignore", 0), "true")) {
          my_free(_ALLOC_ID_, &tmparc.prop_ptr);
          continue;
        }

        i=lasta[c];
        my_realloc(_ALLOC_ID_, &aa[c],(i+1)*sizeof(xArc));

        aa[c][i].x = tmparc.x;
        aa[c][i].y = tmparc.y;
        aa[c][i].r = tmparc.r;
        aa[c][i].a = tmparc.a;
        aa[c][i].b = tmparc.b;
        aa[c][i].prop_ptr = tmparc.prop_ptr;

        if (level>0) {
          rot = lcc[level].rot; flip = lcc[level].flip;
          if (flip) {
            angle = 270. * rot + 180. - aa[c][i].b - aa[c][i].a;
          }
          else {
            angle = aa[c][i].a + rot * 270.;
          }
          angle = fmod(angle, 360.);
          if (angle < 0.) angle += 360.;
          ROTATION(rot, flip, 0.0, 0.0, aa[c][i].x, aa[c][i].y, rx1, ry1);
          aa[c][i].x = lcc[level].x0 + rx1;  aa[c][i].y = lcc[level].y0 + ry1;
          aa[c][i].a = angle;
        }
        fill_ptr = get_tok_value(aa[c][i].prop_ptr,"fill",0);
        if( !strcmp(fill_ptr, "full") )
          aa[c][i].fill = 2; /* bit 1: solid fill (not stiaaled) */
        else if( !strboolcmp(fill_ptr, "true") )
          aa[c][i].fill = 1;
        else
          aa[c][i].fill = 0;
        attr = get_tok_value(aa[c][i].prop_ptr,"dash", 0);
        if( strcmp(attr, "") ) {
          int d = atoi(attr);
          aa[c][i].dash = (short)(d >= 0 ? d : 0);
        } else
          aa[c][i].dash = 0;
        aa[c][i].bus = get_attr_val(get_tok_value(aa[c][i].prop_ptr,"bus", 0));
        aa[c][i].sel = 0;
        dbg(2, "l_s_d(): loaded arc: ptr=%lx\n", (unsigned long)aa[c]);
        lasta[c]++;
        break;
      case 'B':
        fscan_ret = fscanf(lcc[level].fd, "%d",&c);
        if(fscan_ret != 1 || c < 0 || c>=cadlayers) {
          fprintf(errfp,"l_s_d(): WARNING: wrong or missing box layer\n");
          read_line(lcc[level].fd, 0);
          continue;
        }

        if(fscanf(lcc[level].fd, "%lf %lf %lf %lf ",&tmprect.x1, &tmprect.y1,
           &tmprect.x2, &tmprect.y2) < 4 ) {
          fprintf(errfp,"l_s_d(): WARNING:  missing fields for LINE object, ignoring\n");
          read_line(lcc[level].fd, 0);
          continue;
        }
        tmprect.prop_ptr = NULL;
        load_ascii_string(&tmprect.prop_ptr, lcc[level].fd);

        if( !strboolcmp(get_tok_value(tmprect.prop_ptr, "symbol_ignore", 0), "true")) {
          my_free(_ALLOC_ID_, &tmprect.prop_ptr);
          continue;
        }

        if (level>0 && c == PINLAYER) c = 7; /* Don't care about pins inside SYM: set on different layer */
        i=lastr[c];
        my_realloc(_ALLOC_ID_, &bb[c],(i+1)*sizeof(xRect));

        bb[c][i].x1 = tmprect.x1;
        bb[c][i].y1 = tmprect.y1;
        bb[c][i].x2 = tmprect.x2;
        bb[c][i].y2 = tmprect.y2;
        bb[c][i].prop_ptr = tmprect.prop_ptr;

        if (level>0) {
          rot = lcc[level].rot; flip = lcc[level].flip;
          ROTATION(rot, flip, 0.0, 0.0, bb[c][i].x1, bb[c][i].y1, rx1, ry1);
          ROTATION(rot, flip, 0.0, 0.0, bb[c][i].x2, bb[c][i].y2, rx2, ry2);
          bb[c][i].x1 = lcc[level].x0 + rx1;  bb[c][i].y1 = lcc[level].y0 + ry1;
          bb[c][i].x2 = lcc[level].x0 + rx2;  bb[c][i].y2 = lcc[level].y0 + ry2;
        }
        RECTORDER(bb[c][i].x1, bb[c][i].y1, bb[c][i].x2, bb[c][i].y2);
        /* don't load graphs of LCC schematic instances */
        if(strstr(get_tok_value(bb[c][i].prop_ptr, "flags", 0), "graph")) {
          my_free(_ALLOC_ID_, &bb[c][i].prop_ptr);
          continue;
        }
        dbg(2, "l_s_d(): loaded rect: ptr=%lx\n", (unsigned long)bb[c]);
        fill_ptr = get_tok_value(bb[c][i].prop_ptr,"fill",0);
        if( !strcmp(fill_ptr, "full") )
          bb[c][i].fill = 2;
        else if( !strboolcmp(fill_ptr, "false") )
          bb[c][i].fill = 0;
        else
          bb[c][i].fill = 1;
        attr = get_tok_value(bb[c][i].prop_ptr,"dash", 0);
        if( strcmp(attr, "") ) {
          int d = atoi(attr);
          bb[c][i].dash = (short)(d >= 0 ? d : 0);
        } else bb[c][i].dash = 0;

        bb[c][i].bus = get_attr_val(get_tok_value(bb[c][i].prop_ptr,"bus", 0));
        attr = get_tok_value(bb[c][i].prop_ptr,"ellipse", 0);
        if( strcmp(attr, "") ) {
          int a;
          int b;
          if(sscanf(attr, "%d%*[ ,]%d", &a, &b) != 2) {
            a = 0;
            b = 360;
          }
          bb[c][i].ellipse_a = a;
          bb[c][i].ellipse_b = b;
        } else {
          bb[c][i].ellipse_a = -1;
          bb[c][i].ellipse_b = -1;
        }

        bb[c][i].sel = 0;
        bb[c][i].extraptr = NULL;
        set_rect_flags(&bb[c][i]);
        lastr[c]++;
        break;
      case 'T':
        tmptext.floater_instname = tmptext.prop_ptr = tmptext.txt_ptr = tmptext.font = tmptext.floater_ptr = NULL;
        load_ascii_string(&tmptext.txt_ptr, lcc[level].fd);
        if(fscanf(lcc[level].fd, "%lf %lf %hd %hd %lf %lf ",&tmptext.x0, &tmptext.y0, &tmptext.rot,
           &tmptext.flip, &tmptext.xscale, &tmptext.yscale) < 6 ) {
          fprintf(errfp,"l_s_d(): WARNING:  missing fields for Text object, ignoring\n");
          read_line(lcc[level].fd, 0);
          continue;
        }
        load_ascii_string(&tmptext.prop_ptr, lcc[level].fd);

        is_floater = 0;
        get_tok_value(tmptext.prop_ptr, "name", 2);
        if(xctx->tok_size) is_floater = 1; /* get rid of floater texts in LCC symbols */
        else {
          get_tok_value(tmptext.prop_ptr, "floater", 2);
          if(xctx->tok_size) is_floater = 1; /* get rid of floater texts in LCC symbols */
        }
        if( !strboolcmp(get_tok_value(tmptext.prop_ptr, "symbol_ignore", 0), "true") || is_floater) {
          my_free(_ALLOC_ID_, &tmptext.prop_ptr);
          my_free(_ALLOC_ID_, &tmptext.txt_ptr);
          continue;
        }
        i=lastt;
        my_realloc(_ALLOC_ID_, &tt,(i+1)*sizeof(xText));
        tt[i].font=NULL;
        tt[i].owner_pin_id=0; /* symbol-def texts are real, never synthesized pin views */
        tt[i].txt_ptr = tmptext.txt_ptr;
        tt[i].x0 = tmptext.x0;
        tt[i].y0 = tmptext.y0;
        tt[i].rot = tmptext.rot;
        tt[i].flip = tmptext.flip;
        tt[i].xscale = tmptext.xscale;
        tt[i].yscale = tmptext.yscale;
        tt[i].prop_ptr = tmptext.prop_ptr;
        tt[i].floater_ptr = tmptext.floater_ptr;
        tt[i].floater_instname = tmptext.floater_instname;
        dbg(1, "l_s_d(): txt1: level=%d tt[i].txt_ptr=%s, i=%d\n", level, tt[i].txt_ptr, i);
        if (level>0) {
          const char* tmp = translate2(lcc, level, tt[i].txt_ptr);
          dbg(1, "l_s_d(): txt2: tt[i].txt_ptr=%s, i=%d\n",  tt[i].txt_ptr, i);
          rot = lcc[level].rot; flip = lcc[level].flip;
          my_strdup2(_ALLOC_ID_, &tt[i].txt_ptr, tmp);
          dbg(1, "l_s_d(): txt3: tt[i].txt_ptr=%s, i=%d\n",  tt[i].txt_ptr, i);
          /* allow annotation inside LCC instances. */
          if(!strcmp(tt[i].txt_ptr, "@spice_get_voltage")) {
            /* prop_ptr is the attribute string of last loaded LCC component */
            const char *lab;
            size_t new_size = 0;
            char *path = NULL;
            if(level > 1) { /* add parent LCC instance names (X1, Xinv etc) */
              int i;
              for(i = 1; i <level; ++i) {
                const char *instname = get_tok_value(lcc[i].prop_ptr, "name", 0);
                my_strcat(_ALLOC_ID_, &path, instname);
                my_strcat(_ALLOC_ID_, &path, ".");
              }
            }
            if(path) new_size += strlen(path);
            lab = get_tok_value(prop_ptr, "lab", 0);
            new_size += strlen(lab) + 21; /* @spice_get_voltage(<lab>) */
            my_realloc(_ALLOC_ID_, &tt[i].txt_ptr, new_size);
            my_snprintf(tt[i].txt_ptr, new_size, "@spice_get_voltage(%s%s)", path ? path : "", lab);
            my_free(_ALLOC_ID_, &path);
            dbg(1, " --> tt[i].txt_ptr=%s\n", tt[i].txt_ptr);
          }
          /* @spice_get_current or @spice_get_current<n> */
          if(!strncmp(tt[i].txt_ptr, "@spice_get_current", 18)) {
            /* prop_ptr is the attribute string of last loaded LCC component */
            const char *dev;
            size_t new_size = 0;
            char *txt_ptr = NULL;
            char *path = NULL;
            if(level > 1) { /* add parent LCC instance names (X1, Xinv etc) */
              int i;
              for(i = 1; i <level; ++i) {
                const char *instname = get_tok_value(lcc[i].prop_ptr, "name", 0);
                my_strcat(_ALLOC_ID_, &path, instname);
                my_strcat(_ALLOC_ID_, &path, ".");
              }
            }
            if(path) new_size += strlen(path);
            dev = get_tok_value(prop_ptr, "name", 0);
            new_size += strlen(tt[i].txt_ptr) + strlen(dev) + 2 + 1; /* tok(<dev>) */
            my_realloc(_ALLOC_ID_, &txt_ptr, new_size);
            my_snprintf(txt_ptr, new_size, "%s(%s%s)", tt[i].txt_ptr, path ? path : "", dev);
            my_free(_ALLOC_ID_, &tt[i].txt_ptr);
            tt[i].txt_ptr = txt_ptr;
            my_free(_ALLOC_ID_, &path);
            dbg(1, "--> tt[i].txt_ptr=%s\n", tt[i].txt_ptr);
          }
          ROTATION(rot, flip, 0.0, 0.0, tt[i].x0, tt[i].y0, rx1, ry1);
          tt[i].x0 = lcc[level].x0 + rx1;  tt[i].y0 = lcc[level].y0 + ry1;
          tt[i].rot = (tt[i].rot + ((lcc[level].flip && (tt[i].rot & 1)) ?
                      lcc[level].rot + 2 : lcc[level].rot)) & 0x3;
          tt[i].flip = lcc[level].flip ^ tt[i].flip;
        }
        if(level > 0 && symtype && !strcmp(symtype, "label")) {
          char lay[30];
          my_snprintf(lay, S(lay), " layer=%d", WIRELAYER);
          my_strcat(_ALLOC_ID_, &tt[i].prop_ptr, lay);
        }
        dbg(1, "l_s_d(): loaded text : t=%s p=%s\n", tt[i].txt_ptr, tt[i].prop_ptr ? tt[i].prop_ptr : "<NULL>");
        set_text_flags(&tt[i]);
        ++lastt;
        break;
      case 'N': /* store wires as lines on layer WIRELAYER. */

        tmpline.prop_ptr = NULL;
        if(fscanf(lcc[level].fd, "%lf %lf %lf %lf ",&tmpline.x1, &tmpline.y1,
           &tmpline.x2, &tmpline.y2) < 4 ) {
          fprintf(errfp,"l_s_d(): WARNING:  missing fields for LINE object, ignoring\n");
          read_line(lcc[level].fd, 0);
          continue;
        }
        load_ascii_string(&tmpline.prop_ptr, lcc[level].fd);

        if( !strboolcmp(get_tok_value(tmpline.prop_ptr, "symbol_ignore", 0), "true")) {
          my_free(_ALLOC_ID_, &tmpline.prop_ptr);
          continue;
        }

        i = lastl[WIRELAYER];
        my_realloc(_ALLOC_ID_, &ll[WIRELAYER],(i+1)*sizeof(xLine));
        ll[WIRELAYER][i].x1 = tmpline.x1;
        ll[WIRELAYER][i].y1 = tmpline.y1;
        ll[WIRELAYER][i].x2 = tmpline.x2;
        ll[WIRELAYER][i].y2 = tmpline.y2;
        ll[WIRELAYER][i].prop_ptr = tmpline.prop_ptr;

        if (level>0) {
          rot = lcc[level].rot; flip = lcc[level].flip;
          ROTATION(rot, flip, 0.0, 0.0, ll[WIRELAYER][i].x1, ll[WIRELAYER][i].y1, rx1, ry1);
          ROTATION(rot, flip, 0.0, 0.0, ll[WIRELAYER][i].x2, ll[WIRELAYER][i].y2, rx2, ry2);
          ll[WIRELAYER][i].x1 = lcc[level].x0 + rx1;  ll[WIRELAYER][i].y1 = lcc[level].y0 + ry1;
          ll[WIRELAYER][i].x2 = lcc[level].x0 + rx2;  ll[WIRELAYER][i].y2 = lcc[level].y0 + ry2;
        }
        ORDER(ll[WIRELAYER][i].x1, ll[WIRELAYER][i].y1, ll[WIRELAYER][i].x2, ll[WIRELAYER][i].y2);
        dbg(2, "l_s_d(): loaded line: ptr=%lx\n", (unsigned long)ll[WIRELAYER]);
        ll[WIRELAYER][i].dash = 0;
        ll[WIRELAYER][i].bus = get_attr_val(get_tok_value(ll[WIRELAYER][i].prop_ptr, "bus", 0));
        ll[WIRELAYER][i].sel = 0;
        lastl[WIRELAYER]++;
        break;
      case 'C': /* symbol is LCC: contains components */
         load_ascii_string(&symname, lcc[level].fd);
         if (fscanf(lcc[level].fd, "%lf %lf %hd %hd", &inst_x0, &inst_y0, &inst_rot, &inst_flip) < 4) {
           fprintf(errfp, "l_s_d(): WARNING: missing fields for COMPONENT object, ignoring\n");
           read_line(lcc[level].fd, 0);
           continue;
         }
         load_ascii_string(&prop_ptr, lcc[level].fd);
         dbg(1, "l_s_d() component: level=%d, sym=%s, prop_ptr = %s\n", level, symname, prop_ptr);
         if(level + 1 >=CADMAXHIER) {
           fprintf(errfp, "l_s_d(): Symbol recursively instantiating symbol: max depth reached, skipping\n");
           if(has_x) tcleval("alert_ {Symbol recursively instantiating symbol: max depth reached, skipping} {} 1");
           endfile = 1;
           continue;
         }

         if(generator) {
           /* for generators (data from a pipe) can not inspect next line (fseek/ftell) looking for
            * embedded symbols. Assume no embedded symbol follows */
           fd_tmp = NULL;
           get_sym_type(symname, &symtype, NULL, fd_tmp, &sym_n_pins);
         } else {
           filepos = xftell(lcc[level].fd); /* store file pointer position to inspect next line */
           fd_tmp = NULL;
           read_line(lcc[level].fd, 1);
           fscan_ret = fscanf(lcc[level].fd, " "); /* eat whitespaces including newline */
           if(fscanf(lcc[level].fd," %c",&ch)!=EOF) {
             if( ch == '[') {
               fd_tmp = lcc[level].fd;
             }
           }
           /* get symbol type by looking into list of loaded symbols or (if not found) by
            * opening/closing the symbol file and getting the 'type' attribute from global symbol attributes
            * if fd_tmp set read symbol from embedded tags '[...]' */
           get_sym_type(symname, &symtype, NULL, fd_tmp, &sym_n_pins);
           xfseek(lcc[level].fd, filepos, SEEK_SET); /* rewind file pointer */
         }
         dbg(1, "l_s_d(): level=%d, symname=%s symtype=%s\n", level, symname, symtype);

         if(  /* add here symbol types not to consider when loading schematic-as-symbol instances */
             !symtype ||
             !strcmp(symtype, "logo") ||
             !strcmp(symtype, "netlist_commands") ||
             !strcmp(symtype, "netlist_options") ||
             !strcmp(symtype, "arch_declarations") ||
             !strcmp(symtype, "architecture") ||
             !strcmp(symtype, "attributes") ||
             !strcmp(symtype, "package") ||
             !strcmp(symtype, "port_attributes") ||
             !strcmp(symtype, "use") ||
             !strcmp(symtype, "launcher") ||
             !strcmp(symtype, "verilog_preprocessor") ||
             !strcmp(symtype, "timescale")
           ) break;
         if(!strboolcmp(get_tok_value(prop_ptr, "symbol_ignore", 0), "true")) break;
         /* add PINLAYER boxes (symbol pins) at schematic i/o/iopin coordinates. */
         if( level==0 && IS_PIN(symtype) ) {
           add_pinlayer_boxes(lastr, bb, symtype, prop_ptr, inst_x0, inst_y0);
         }
         /* build symbol filename to be loaded */
         if (!strcmp(xctx->file_version, "1.0")) {
           my_strncpy(sympath, abs_sym_path(symname, ".sym"), S(sympath));
         }
         else {
           my_strncpy(sympath, abs_sym_path(symname, ""), S(sympath));
         }
         /* replace i/o/iopin.sym filename with better looking (for LCC symbol) pins */
         use_lcc_pins(level, symtype, &sympath);

         dbg(1, "l_s_d(): fopen2(%s), level=%d\n",sympath, level);
         /* find out if symbol is in an external file or embedded, set fd_tmp accordingly */
         if ((fd_tmp = my_fopen(sympath, fopen_read_mode)) == NULL) {
           char c;
           fprintf(errfp, "l_s_d(): unable to open file to read schematic: %s\n", sympath);
           if(!generator) {
             filepos = xftell(lcc[level].fd); /* store file pointer position to inspect next char */
             read_line(lcc[level].fd, 1);
             fscan_ret = fscanf(lcc[level].fd, " ");
             if(fscanf(lcc[level].fd," %c",&c)!=EOF) {
               if( c == '[') {
                 fd_tmp = lcc[level].fd;
               } else {
                 xfseek(lcc[level].fd, filepos, SEEK_SET); /* rewind file pointer */
               }
             }
           }
         }
         if(fd_tmp) {
           if (level+1 >= max_level) {
             my_realloc(_ALLOC_ID_, &lcc, (max_level + 1) * sizeof(Lcc));
             max_level++;
           }
           ++level;
           incremented_level = 1;
           lcc[level].fd = fd_tmp;
           lcc[level].prop_ptr = NULL;
           lcc[level].symname = NULL;
           lcc[level].x0 = inst_x0;
           lcc[level].y0 = inst_y0;
           lcc[level].rot = inst_rot;
           lcc[level].flip = inst_flip;
           /* calculate LCC sub-schematic x0, y0, rotation and flip */
           if (level > 1) {
             short rot, flip;
             static const int map[4]={0,3,2,1};

             flip = lcc[level-1].flip;
             rot = lcc[level-1].rot;
             ROTATION(rot, flip, 0.0, 0.0, lcc[level].x0, lcc[level].y0,lcc[level].x0, lcc[level].y0);
             lcc[level].rot = (short)((lcc[(level-1)].flip ? map[lcc[level].rot] :
                              lcc[level].rot) + lcc[(level-1)].rot);
             lcc[level].rot &= 0x3;
             lcc[level].flip = lcc[level].flip ^ lcc[level-1].flip;
             lcc[level].x0 += lcc[(level-1)].x0;
             lcc[level].y0 += lcc[(level-1)].y0;
           }
           my_strdup(_ALLOC_ID_, &lcc[level].prop_ptr, prop_ptr);
           my_strdup(_ALLOC_ID_, &lcc[level].symname, symname);
           dbg(1, "level incremented: level=%d, symname=%s, prop_ptr=%s sympath=%s\n",
             level, symname, prop_ptr, sympath);
         }
         break;
      case '[':
        while(1) { /* skip embedded [ ... ] */
          skip_line = read_line(lcc[level].fd, 1);
          if(!skip_line || !strncmp(skip_line, "]", 1)) break;
          fscan_ret = fscanf(lcc[level].fd, " ");
        }
        break;
      case ']':
        if(level) {
          my_free(_ALLOC_ID_, &lcc[level].prop_ptr);
          my_free(_ALLOC_ID_, &lcc[level].symname);
          --level;
        } else {
          endfile=1;
        }
        break;
      default:
        if( tag[0] == '{' ) ungetc(tag[0], lcc[level].fd);
        read_record(tag[0], lcc[level].fd, 0);
        break;
    } /* switch(tag[0]) */
    /* if a 'C' line was encountered and level was incremented, rest of line must be read
       with lcc[level-1].fd file pointer */
    if(incremented_level)
      read_line(lcc[level-1].fd, 0); /* discard any remaining characters till (but not including) newline */
    else
      read_line(lcc[level].fd, 0); /* discard any remaining characters till (but not including) newline */
  } /* while(1) */
  if(!embed_fd) {
    dbg(1, "l_s_d(): fclose2, level=%d, fd=%p\n", level, lcc[0].fd);
    if(generator) pclose(lcc[0].fd);
    else fclose(lcc[0].fd);
  }
  if(embed_fd || strstr(transl_name, ".xschem_embedded_")) {
    symbol[symbols].flags |= EMBEDDED;
  } else {
    symbol[symbols].flags &= ~EMBEDDED;
  }
  dbg(2, "l_s_d(): finished parsing file\n");
  for(c=0;c<cadlayers; ++c)
  {
   symbol[symbols].arcs[c] = lasta[c];
   symbol[symbols].lines[c] = lastl[c];
   symbol[symbols].rects[c] = lastr[c];
   symbol[symbols].polygons[c] = lastp[c];
   symbol[symbols].arc[c] = aa[c];
   symbol[symbols].line[c] = ll[c];
   symbol[symbols].poly[c] = pp[c];
   symbol[symbols].rect[c] = bb[c];
  }
  symbol[symbols].texts = lastt;
  symbol[symbols].text = tt;
  calc_symbol_bbox(symbols);
  /* given a .sch file used as instance in LCC schematics, order its pin
   * as in corresponding .sym file if it exists */
  align_sch_pins_with_sym(transl_name, symbols);
  symbol[symbols].dep = dep_collect; /* issue 2176: the symbol's record owns the notes from here */
  symbol[symbols].deps = dep_collect_n;
  symbol[symbols].hangs = dep_collect_asked;
  dep_collect = dep_outer;
  dep_collect_n = dep_outer_n;
  dep_collect_on = dep_outer_on;
  dep_collect_asked = dep_outer_asked;
  my_free(_ALLOC_ID_, &prop_ptr);
  my_free(_ALLOC_ID_, &lastl);
  my_free(_ALLOC_ID_, &lastr);
  my_free(_ALLOC_ID_, &lastp);
  my_free(_ALLOC_ID_, &lasta);
  my_free(_ALLOC_ID_, &ll);
  my_free(_ALLOC_ID_, &bb);
  my_free(_ALLOC_ID_, &aa);
  my_free(_ALLOC_ID_, &pp);
  my_free(_ALLOC_ID_, &lcc);
  my_free(_ALLOC_ID_, &aux_ptr);
  my_free(_ALLOC_ID_, &symname);
  my_free(_ALLOC_ID_, &symtype);
  recursion_counter--;
  sort_symbol_pins(xctx->sym[xctx->symbols].rect[PINLAYER],
                   xctx->sym[xctx->symbols].rects[PINLAYER],
                   xctx->sym[xctx->symbols].name);
  xctx->symbols++;
  my_free(_ALLOC_ID_, &transl_name);
  return 1;
}

void make_schematic_symbol_from_sel(void)
{
  char filename[PATH_MAX] = "";
  char name[1024];

  my_snprintf(name, S(name), "save_file_dialog {Save file} * INITIALLOADDIR");
  tcleval(name);
  my_strncpy(filename, tclresult(), S(filename));
  if (!strcmp(filename, xctx->sch[xctx->currsch])) {
    if (has_x)
      tcleval("tk_messageBox -type ok -parent [xschem get topwindow] "
              "-message {Cannot overwrite current schematic}");
  }
  else if (strlen(filename)) {
    /* issue 1975: a schematic that could not be written is not made: the selection stays on
     * the sheet (it used to be deleted and a symbol with no file put in its place) and no
     * undo step is taken for nothing */
    if(!make_schematic(filename)) return;
    if (xctx->lastsel) xctx->push_undo();
    delete(0/*to_push_undo*/);
    place_symbol(-1, filename, 0, 0, 0, 0, NULL, 4, 1, 0/*to_push_undo*/);
    if (has_x)
    {
      my_snprintf(name, S(name),
        "tk_messageBox -type okcancel -parent [xschem get topwindow] "
        "-message {do you want to make symbol view for %s ?}", filename);
      tcleval(name);
    }
    if (!has_x || !strcmp(tclresult(), "ok")) {
      my_snprintf(name, S(name), "make_symbol_lcc {%s}", filename);
      dbg(1, "make_symbol_lcc(): making symbol: name=%s\n", filename);
      tcleval(name);
    }
    draw();
    /* self-log only on the real edit: a cancelled Save dialog (empty filename) or a
     * name equal to the current schematic skips this whole block -> no phantom line.
     * ONLY log site for every entry: menu/script subcommand AND the Ctrl+Shift+H registered
     * action -- its actions.csv row is nolog (issue 0124), so dispatch's Layer A fallback
     * never fires (it used to phantom-log a cancelled dialog). */
    log_action("xschem make_sch_from_sel");
  }
}

void create_sch_from_sym(void)
{
  xSymbol *ptr;
  int i, j, npin, ypos;
  double x;
  int p=0;
  xRect *rct;
  FILE *fd;
  char *pindir[3] = {"in", "out", "inout"};
  char *pinname[3] = {NULL, NULL, NULL};
  char *generic_pin = NULL;

  char *dir = NULL;
  char *prop = NULL;
  char schname[PATH_MAX];
  char msg[PATH_MAX + 100];
  char *sub_prop;
  char *sub2_prop=NULL;
  char *str=NULL;
  struct stat buf;
  char *sch = NULL;
  size_t ln;
  Beside_write bw;

  /* issue 2384: the four pins are the editor's own symbols (own_symbol_path, xschem.tcl: the
   * registry's library `devices` first, then the walk of the library path). The first one
   * that is found nowhere is said, with the file and the cure, and the others are not asked:
   * one sentence, and no schematic is written. */
  my_strdup(_ALLOC_ID_, &pinname[0], tcleval(
    "rel_sym_path [own_symbol_path ipin.sym {Make schematic from symbol} {no schematic was written}]"));
  if(pinname[0]) my_strdup(_ALLOC_ID_, &pinname[1], tcleval(
    "rel_sym_path [own_symbol_path opin.sym {Make schematic from symbol} {no schematic was written}]"));
  if(pinname[1]) my_strdup(_ALLOC_ID_, &pinname[2], tcleval(
    "rel_sym_path [own_symbol_path iopin.sym {Make schematic from symbol} {no schematic was written}]"));
  if(pinname[2]) my_strdup(_ALLOC_ID_, &generic_pin, tcleval(
    "rel_sym_path [own_symbol_path generic_pin.sym {Make schematic from symbol} {no schematic was written}]"));

  if(pinname[0] && pinname[1] && pinname[2] && generic_pin) {
    rebuild_selected_array();
    if(xctx->lastsel > 1)  return;
    if(xctx->lastsel==1 && xctx->sel_array[0].type==ELEMENT)
    {
      my_strdup2(_ALLOC_ID_, &sch,
        get_tok_value(xctx->sym[xctx->inst[xctx->sel_array[0].n].ptr].prop_ptr, "schematic", 0));
      my_strncpy(schname, abs_sym_path(sch, ""), S(schname));
      my_free(_ALLOC_ID_, &sch);
      if(!schname[0]) {
        my_strncpy(schname, add_ext(abs_sym_path(tcl_hook2(xctx->inst[xctx->sel_array[0].n].name), ""),
             ".sch"), S(schname));
      }
      if( !stat(schname, &buf) ) {
        my_snprintf(msg, S(msg), "Create schematic file: %s?\n"
            "WARNING: This schematic file already exists, it will be overwritten", schname);
        tcl_call("ask_save", msg, NULL, NULL);
        if(strcmp(tclresult(), "yes") ) {
          return;
        }
      }
      /* issue 1975: the same road as the save (beside_open()): a schematic that is there
       * (the warning above was answered Yes) is as it was when this write fails. It used to
       * be emptied by the open, and neither the write nor the close was checked */
      if(!(fd=beside_open(schname, &bw)))
      {
        fprintf(errfp, "create_sch_from_sym(): problems opening file %s \n",schname);
        other_write_failed_alert("schematic", schname); /* issue 1975 */
        return;
      }
      fprintf(fd, "v {xschem version=%s file_version=%s}\n", XSCHEM_VERSION, XSCHEM_FILE_VERSION);
      fprintf(fd, "G {}");
      fputc('\n', fd);
      fprintf(fd, "V {}");
      fputc('\n', fd);
      fprintf(fd, "E {}");
      fputc('\n', fd);
      fprintf(fd, "S {}");
      fputc('\n', fd);
      ptr = xctx->inst[xctx->sel_array[0].n].ptr+xctx->sym;
      npin = ptr->rects[GENERICLAYER];
      rct = ptr->rect[GENERICLAYER];
      ypos=0;
      for(i=0;i<npin; ++i) {
        my_strdup(_ALLOC_ID_, &prop, rct[i].prop_ptr);
        if(!prop) continue;
        sub_prop=strstr(prop,"name=")+5;
        if(!sub_prop) continue;
        x=-120.0;
        ln = 100+strlen(sub_prop);
        my_realloc(_ALLOC_ID_, &str, ln);
        my_snprintf(str, ln, "name=g%d lab=%s", p++, sub_prop);
        fprintf(fd, "C {%s} %.16g %.16g %.16g %.16g ", generic_pin, x, 20.0*(ypos++), 0.0, 0.0 );
        save_ascii_string(str, fd, 1);
      } /* for(i) */
      npin = ptr->rects[PINLAYER];
      rct = ptr->rect[PINLAYER];
      for(j=0;j<3; ++j) {
        if(j==1) ypos=0;
        for(i=0;i<npin; ++i) {
          my_strdup(_ALLOC_ID_, &prop, rct[i].prop_ptr);
          if(!prop) continue;
          sub_prop=strstr(prop,"name=")+5;
          if(!sub_prop) continue;
          /* remove dir=... from prop string 20171004 */
          my_strdup(_ALLOC_ID_, &sub2_prop, subst_token(sub_prop, "dir", NULL));

          my_strdup(_ALLOC_ID_, &dir, get_tok_value(rct[i].prop_ptr,"dir",0));
          if(!sub2_prop) continue;
          if(!dir) continue;
          if(j==0) x=-120.0; else x=120.0;
          if(!strcmp(dir, pindir[j])) {
            ln = 100+strlen(sub2_prop);
            my_realloc(_ALLOC_ID_, &str, ln);
            my_snprintf(str, ln, "name=g%d lab=%s", p++, sub2_prop);
            fprintf(fd, "C {%s} %.16g %.16g %.16g %.16g ", pinname[j], x, 20.0*(ypos++), 0.0, 0.0);
            save_ascii_string(str, fd, 1);
          } /* if() */
        } /* for(i) */
      }  /* for(j) */
      {
        int wr_ok = 1;
        if(ferror(fd)) wr_ok = 0;
        if(fflush(fd)) wr_ok = 0;
        beside_last_bits(fd, &bw); /* issue 1990 */
        if(fclose(fd)) wr_ok = 0;
        if(!beside_close(schname, &bw, wr_ok)) {
          fprintf(errfp, "create_sch_from_sym(): the write of %s failed\n", schname);
          if(bw.cut && !bw.exists) unlink_made(schname); /* a cut file is not left under a new name */
          other_write_failed_alert(bw.cut && bw.exists ? "schematic_cut" : "schematic", schname);
          my_free(_ALLOC_ID_, &dir);
          my_free(_ALLOC_ID_, &prop);
          my_free(_ALLOC_ID_, &sub2_prop);
          my_free(_ALLOC_ID_, &str);
          my_free(_ALLOC_ID_, &pinname[0]);
          my_free(_ALLOC_ID_, &pinname[1]);
          my_free(_ALLOC_ID_, &pinname[2]);
          my_free(_ALLOC_ID_, &generic_pin);
          return;
        }
      }
      /* self-log only after the schematic file is actually written -- the many early
       * returns (multi-select, non-element selection, declined overwrite, fopen
       * failure, pins-not-found) leave no line. Covers `xschem make_sch` (menu/script)
       * and the Ctrl+L inline keyboard handler; both call create_sch_from_sym(). */
      log_action("xschem make_sch");
    } /* if(xctx->lastsel...) */
    my_free(_ALLOC_ID_, &dir);
    my_free(_ALLOC_ID_, &prop);
    my_free(_ALLOC_ID_, &sub2_prop);
    my_free(_ALLOC_ID_, &str);
  } else {
    /* issue 2384: said by own_symbol_path above, in the Command window and on the status line.
     * No schematic was written: the wrapper of the press is told that the door did nothing
     * (the menu's entry leaves `# declined: xschem make_sch`, a typed line becomes its
     * comment), so that the line given again where the pins are found writes no file the
     * session never wrote. */
    dbg(1, "create_sch_from_sym(): location of schematic pins not found\n");
    own_symbol_declined("xschem", "make_sch");
  }
  my_free(_ALLOC_ID_, &pinname[0]);
  my_free(_ALLOC_ID_, &pinname[1]);
  my_free(_ALLOC_ID_, &pinname[2]);
  my_free(_ALLOC_ID_, &generic_pin);
}

int descend_symbol(void)
{
  char *str=NULL;
  FILE *fd;
  char name[PATH_MAX];
  char name_embedded[PATH_MAX];
  char instname_log[256]; /* raw instname captured for the outcome-level action log */
  int n = 0;
  struct stat buf;
  int save_netlist_type = xctx->netlist_type;
  instname_log[0] = '\0';
  descend_clear_error();
  if(xctx->currsch + 1 >= CADMAXHIER) {
    char msg[128];
    my_snprintf(msg, S(msg), "Descend symbol: maximum hierarchy depth (%d) reached", CADMAXHIER);
    dbg(0, "descend_symbol(): max hierarchy depth reached: %d", CADMAXHIER);
    descend_set_error("maxdepth", NULL, msg, 1);
    return 0;
  }

  /* was: `rebuild_selected_array(); if(lastsel > 1) return 0;` plus a trailing
   * `else return 0`. Three silent exits on a verb the user reached by pressing
   * `i` on something they picked -- and the lastsel phrasing refused selections
   * the user cannot see: an instance plus its own INST_PIN counts 2 while
   * `xschem selected_set` (and the screen) show exactly one symbol (issue 0249).
   * The picker counts ELEMENTs, refuses a genuinely ambiguous pick (multi_ok = 0)
   * and SAYS which of the three mistakes it was. */
  if(descend_pick_target(&n, 0, "Descend symbol")) {
    /* No save prompt on descend into a NON-embedded symbol (B6, mirrors
     * descend_schematic/B5): a genuine edit to the parent schematic was already
     * persisted to cellName~.sch by the autosave hook (set_modify -> write_backup),
     * and go_back() reloads that backup, restoring the unsaved edits and the
     * modified flag, so descending is not a save point and must not prompt.
     *
     * EXCEPTION: an embedded symbol (embed attr or EMBEDDED flag -- the same
     * predicate used below to dump the .xschem_embedded_ temp file) is still
     * handled by the legacy save path. go_back's embedded return (from_embedded_sym)
     * reloads the parent from DISK, not from cellName~.sch, so without this prompt
     * the parent's unsaved edits would be silently lost. Embedded-symbol editing is
     * deferred (see doc/claude/specs/descend_hierarchy_in_memory.md); until it is handled,
     * keep the guard rather than trade a prompt for data loss. */
    /* issue 1716 G1: a fluid drag still LIVE here (`i` with Button-1 held, or during an 'm' move)
     * is ended as its release would end it (end_live_fluid_drag(), callback.c) so its shapes are
     * declared: for an embedded symbol the save prompt below must see them, otherwise the ~ the
     * go_back adopts must hold them. The embedded case ends it before its prompt; every other one
     * after the missing-symbol refusal, which leaves the drag live, as before. */
    /* issue 2113: the embedded arm asks `save file?`, whose Yes saves: a move or a copy under way
     * is given up before it (door_before_box(), callback.c), and the sentence is said */
    if((xctx->inst[n].ptr+ xctx->sym)->flags & EMBEDDED || xctx->inst[n].embed) {
      int with = 0, gave = door_before_box("Descend", &with);
      door_before_box_say(gave, with);
    }
    if(((xctx->inst[n].ptr+ xctx->sym)->flags & EMBEDDED || xctx->inst[n].embed) &&
       xctx->modified) {
      int ret = save(1, 1);
      /* save() return: 1 saved, -1 user cancel, 0 not saved (errors/declined) */
      if(ret == 0) clear_all_hilights();
      /* user cancel: recorded, not narrated -- the Cancel they clicked IS the feedback.
       * The sentence is still built: speak = 0 is the only thing keeping it quiet. */
      if(ret == -1) {
        descend_set_error("save-cancelled", NULL,
          "Descend symbol: save cancelled -- not descending", 0);
        return 0;
      }
    }
    my_snprintf(name, S(name), "%s", translate(n, xctx->inst[n].name));
    /* dont allow descend in the default missing symbol. issue 0254: the unresolved
     * name is right here and used to be told to nobody -- descend_missing_sym()
     * records `missing-symbol:<name>` and puts it on the held status line. */
    if(descend_missing_sym(n, name)) return 0;
    end_live_fluid_drag(); /* issue 1716 G1, see above (a no-op if the embedded arm ended it) */
    /* issues 1951, 1952: the sheet is left only when its autosave file holds it (descend_carry_check()).
     * Not for an embedded symbol: that arm asked to save above, and its way back reads the parent
     * from disk whatever a file holds (from_embedded_sym, go_back()); it is as it was. */
    if(!((xctx->inst[n].ptr+ xctx->sym)->flags & EMBEDDED || xctx->inst[n].embed) &&
       !descend_carry_check("Descend symbol")) return 0;
    /* capture BEFORE load_schematic replaces the inst array (log emitted at the tail) */
    my_strncpy(instname_log, xctx->inst[n].instname ? xctx->inst[n].instname : "",
               S(instname_log));
  }
  else return 0; /* descend_pick_target() already recorded + spoke the reason */

  /* build up current hierarchy path */
  my_strdup(_ALLOC_ID_,  &str, xctx->inst[n].instname);
  my_strdup(_ALLOC_ID_, &xctx->sch_path[xctx->currsch+1], xctx->sch_path[xctx->currsch]);
  my_strcat(_ALLOC_ID_, &xctx->sch_path[xctx->currsch+1], str);
  my_strcat(_ALLOC_ID_, &xctx->sch_path[xctx->currsch+1], ".");
  if(xctx->portmap[xctx->currsch + 1].table) str_hash_free(&xctx->portmap[xctx->currsch + 1]);
  str_hash_init(&xctx->portmap[xctx->currsch + 1], HASHSIZE);

  xctx->sch_path_hash[xctx->currsch+1] = 0;
  my_free(_ALLOC_ID_, &str);

  /* store hierarchy of inst attributes and sym templates for hierarchic parameter substitution */
  my_strdup(_ALLOC_ID_, &xctx->hier_attr[xctx->currsch].prop_ptr,
            xctx->inst[n].prop_ptr);
  my_strdup(_ALLOC_ID_, &xctx->hier_attr[xctx->currsch].templ,
            xctx->sym[xctx->inst[n].ptr].templ);
  my_strdup(_ALLOC_ID_, &xctx->hier_attr[xctx->currsch].sym_extra,
    get_tok_value(xctx->sym[xctx->inst[n].ptr].prop_ptr, "extra", 0));

  if(!xctx->inst[n].embed)
    /* use -1 to keep track we are descending into symbol from instance with no embed attr
     * we use this info to avoid asking to save parent schematic when returning from a symbol
     * created from a generator */
    xctx->sch_inst_number[xctx->currsch] = -1;
  else
    xctx->sch_inst_number[xctx->currsch] = 1; /* inst number we descend into. For symbol always 1 */
  xctx->previous_instance[xctx->currsch]=n; /* instance we are descending from */

  /* store previous zoom area */
  xctx->zoom_array[xctx->currsch].x=xctx->xorigin;
  xctx->zoom_array[xctx->currsch].y=xctx->yorigin;
  xctx->zoom_array[xctx->currsch].zoom=xctx->zoom;

  if((xctx->inst[n].ptr+ xctx->sym)->flags & EMBEDDED || xctx->inst[n].embed) {
    /* save embedded symbol into a temporary file */
    my_snprintf(name_embedded, S(name_embedded),
      "%s/.xschem_embedded_%d_%s", tclgetvar("XSCHEM_TMP_DIR"), getpid(), get_cell_w_ext(name, 0));
    if(!(fd = fopen(name_embedded, "w")) ) {
      fprintf(errfp, "descend_symbol(): problems opening file %s \n", name_embedded);
    } else {
      save_embedded_symbol(xctx->inst[n].ptr+xctx->sym, fd);
      fclose(fd);
    }
    unselect_all(1);
    remove_symbols(); /* must follow save (if) embedded */
    /* load_symbol(name_embedded); */
    xctx->sch_backup_mine[xctx->currsch] = level_backup_is_mine(); /* issue 1715, see go_back() */
    xctx->sch_backup_from_tab[xctx->currsch] = level_from_tab(); /* issue 2077 */
    level_backup_note(xctx->currsch); /* issue 1999: what that file is, and its bytes */
    xctx->sch_readonly[xctx->currsch] = xctx->readonly; /* issue 1905, see go_back() */
    undo_park_level(NULL, 0); /* issue 2008: an embedded symbol's way back changes the sheet: the list is emptied */
    ++xctx->currsch; /* increment level counter */
    { extern unsigned int level_move_seq; ++level_move_seq; } /* issue 1998, actions.c */
    load_schematic(1, name_embedded, 1, 1);
  } else {
    char *sympath = NULL;
    char *current_dirname_save = NULL;
    int web_url;
    unselect_all(1);
    remove_symbols(); /* must follow save (if) embedded */

    web_url = is_from_web(xctx->current_dirname);

    /* ... we are in a schematic downloaded from web ... */
    if(web_url) {
      /* symbols have already been downloaded while loading parent schematic: set local file path */
      my_mstrcat(_ALLOC_ID_, &sympath, xschem_web_dirname, "/", get_cell_w_ext(tcl_hook2(name), 0), NULL);
      my_strdup(_ALLOC_ID_, &current_dirname_save, xctx->current_dirname); /* save http url */
    }
    if(!sympath || stat(sympath, &buf)) { /* not found */
      dbg(1, "descend_symbol: not found: %s\n", sympath);
      if(is_generator(name)) {
        my_strdup2(_ALLOC_ID_, &sympath, tcl_hook2(name));
      } else {
        my_strdup2(_ALLOC_ID_, &sympath, abs_sym_path(tcl_hook2(name), ""));
      }
    }
    dbg(1, "descend_symbol(): name=%s, sympath=%s, dirname=%s\n", name, sympath, xctx->current_dirname);
    xctx->sch_backup_mine[xctx->currsch] = level_backup_is_mine(); /* issue 1715, see go_back() */
    xctx->sch_backup_from_tab[xctx->currsch] = level_from_tab(); /* issue 2077 */
    level_backup_note(xctx->currsch); /* issue 1999: what that file is, and its bytes */
    xctx->sch_readonly[xctx->currsch] = xctx->readonly; /* issue 1905, see go_back() */
    undo_park_level(sympath, 1); /* issue 2008: the undo list of the sheet that is left waits for the way back up */
    ++xctx->currsch; /* increment level counter */
    { extern unsigned int level_move_seq; ++level_move_seq; } /* issue 1998, actions.c */
    load_schematic(1, sympath, 1, 1);
    if(web_url) {
      /* restore web url current_dirname that is reset by load_schematic with local path */
      my_strncpy(xctx->current_dirname, current_dirname_save, S(xctx->current_dirname));
      my_free(_ALLOC_ID_, &current_dirname_save);
    }
    my_free(_ALLOC_ID_, &sympath);
  }
  if(save_netlist_type != CAD_SYMBOL_ATTRS) xctx->save_netlist_type = save_netlist_type;
  xctx->loaded_symbol = 1;
  xctx->netlist_type = CAD_SYMBOL_ATTRS;
  set_tcl_netlist_type();
  /* Re-arm the animated-highlight tick (issue 0034): descending into a symbol view loads
   * a fresh context whose tick is unarmed and is not a highlight mutation, so an animated
   * (blink/marching-ants) highlight would otherwise freeze. Short-circuits cheaply when
   * nothing animates. */
  net_hilight_anim_update();
  zoom_full(1, 0, 1 + 2 * tclgetboolvar("zoom_full_center"), 0.97);
  /* Self-log at the core (issue 0071 atom 3): the `i` key and the context menu call
   * descend_symbol() directly, bypassing the `xschem descend_symbol` scheduler branch,
   * so the branch is not a coverage point; every caller of this function IS the user
   * verb (1:1 test). All refusal paths (depth limit, empty/multi selection, missing
   * symbol, cancelled embedded save) returned 0 above -> no phantom line. Wrapper
   * copies (context-menu table, Layer A csv) dedup via actionlog_cmd_logged.
   * The `-inst <name>` form is SELF-CONTAINED (replay selects the instance itself):
   * the recording-time selection may come from an unlogged path (hi_descend dialog)
   * whose wrapper line the dedup suppresses, so a bare selection-dependent line
   * would diverge on replay. Empty instname falls back to the bare form + the
   * flushed select_at, like descend_schematic.
   * doc/claude/code_analysis/action_log_coverage_audit_and_core_selflog_refactor.md */
  /* issue 2234: the name is written as a list word (`{xb[1:0]}`), so that a replay reads it as a name */
  if(instname_log[0]) descend_log_line("descend_symbol", n, instname_log, 0, NULL);
  else log_action("xschem descend_symbol");
  return 1;
}

/* 20111023 align selected object to current grid setting */
#define SNAP_TO_GRID(a)  (a=my_round(( a)/c_snap)*c_snap )
void round_schematic_to_grid(double c_snap)
{
 int i, c, n, p;
 rebuild_selected_array();
 for(i=0;i<xctx->lastsel; ++i)
 {
   c = xctx->sel_array[i].col; n = xctx->sel_array[i].n;
   switch(xctx->sel_array[i].type)
   {
     case xTEXT:
       SNAP_TO_GRID(xctx->text[n].x0);
       SNAP_TO_GRID(xctx->text[n].y0);
     break;

     case xRECT:
       if(c == PINLAYER) {
         double midx, midx_round, deltax;
         double midy, midy_round, deltay;
         midx_round = midx = (xctx->rect[c][n].x1 + xctx->rect[c][n].x2) / 2;
         midy_round = midy = (xctx->rect[c][n].y1 + xctx->rect[c][n].y2) / 2;
         SNAP_TO_GRID(midx_round);
         SNAP_TO_GRID(midy_round);
         deltax = midx_round - midx;
         deltay = midy_round - midy;
         xctx->rect[c][n].x1 += deltax;
         xctx->rect[c][n].x2 += deltax;
         xctx->rect[c][n].y1 += deltay;
         xctx->rect[c][n].y2 += deltay;
       } else {
         SNAP_TO_GRID(xctx->rect[c][n].x1);
         SNAP_TO_GRID(xctx->rect[c][n].y1);
         SNAP_TO_GRID(xctx->rect[c][n].x2);
         SNAP_TO_GRID(xctx->rect[c][n].y2);
       }
     break;

     case WIRE:
       SNAP_TO_GRID(xctx->wire[n].x1);
       SNAP_TO_GRID(xctx->wire[n].y1);
       SNAP_TO_GRID(xctx->wire[n].x2);
       SNAP_TO_GRID(xctx->wire[n].y2);
     break;

     case LINE:
       SNAP_TO_GRID(xctx->line[c][n].x1);
       SNAP_TO_GRID(xctx->line[c][n].y1);
       SNAP_TO_GRID(xctx->line[c][n].x2);
       SNAP_TO_GRID(xctx->line[c][n].y2);
     break;

     case ARC:
       SNAP_TO_GRID(xctx->arc[c][n].x);
       SNAP_TO_GRID(xctx->arc[c][n].y);
     break;

     case POLYGON:
       for(p=0;p<xctx->poly[c][n].points; p++) {
         SNAP_TO_GRID(xctx->poly[c][n].x[p]);
         SNAP_TO_GRID(xctx->poly[c][n].y[p]);
       }
     break;

     case ELEMENT:
       SNAP_TO_GRID(xctx->inst[n].x0);
       SNAP_TO_GRID(xctx->inst[n].y0);

       symbol_bbox(n, &xctx->inst[n].x1, &xctx->inst[n].y1, &xctx->inst[n].x2, &xctx->inst[n].y2);
     break;

     default:
     break;
   }
 }
}

/* what: */
/*                      1: save selection */
/*                      2: save clipboard */
/* issue 1975: it answers whether the file holds the selection (1), or could not be opened or
 * written in full (0, with the alert said): a cut asks before it deletes what it copied. */
/* ISSUE 2005: IS THE CLIPBOARD STILL WHAT A CUT OF THIS SHEET WROTE? A paste declares nothing and
 * is in no file until it is put down; a block that was CUT lives nowhere but in the clipboard, and
 * the clipboard is one file for every xschem of the user, written over by the next Ctrl-c. So a
 * paste whose source is the cut of this very sheet keeps what issue 1956 gave it (its third rule):
 * it is declared and written while it hangs, at every door, and comes back put down. The cut notes
 * the clipboard file as it left it (device, inode, size, time: backup_file_stamp()), how often
 * this process has written the clipboard (a Ctrl-c in the same instant would leave the same
 * time) and the sheet; merge_file() (paste.c) asks. The note does not outlive the clipboard being
 * written again by anyone, another sheet in the window, or the block being put down. */
static unsigned int clip_serial = 0;

void clipboard_cut_note(void)
{
  if(!xctx) return;
  xctx->cut_serial = clip_serial;
  backup_file_stamp(clip_file, xctx->cut_stamp, S(xctx->cut_stamp));
  my_strncpy(xctx->cut_sheet, xctx->sch[xctx->currsch] ? xctx->sch[xctx->currsch] : "", S(xctx->cut_sheet));
  xctx->cut_noted = xctx->cut_stamp[0] ? 1 : 0;
  xctx->cut_undo_cur = xctx->no_undo ? -1 : xctx->cur_undo_ptr;
}

int clipboard_holds_this_cut(void)
{
  char now[128];
  if(!xctx || !xctx->cut_noted || xctx->cut_serial != clip_serial) return 0;
  if(strcmp(xctx->cut_sheet, xctx->sch[xctx->currsch] ? xctx->sch[xctx->currsch] : "")) return 0;
  /* `u` has taken the cut back: the block is on the sheet again, so a paste now is a copy of it
   * (`U` makes the cut again, and the note with it) */
  if(xctx->cut_undo_cur >= 0 && xctx->cur_undo_ptr < xctx->cut_undo_cur) return 0;
  backup_file_stamp(clip_file, now, S(now));
  return now[0] && !strcmp(now, xctx->cut_stamp);
}

int save_selection(int what)
{
 FILE *fd;
 int i, c, n, k, ok = 1;
 char *name;

 dbg(3, "save_selection():\n");
 if(what==1)
   name = sel_file;
 else /* what=2 */
   name = clip_file;

 if(!(fd=fopen(name,"w")))
 {
    fprintf(errfp, "save_selection(): problems opening file %s \n", name);
    other_write_failed_alert(what == 1 ? "selection" : "clipboard", name); /* issue 1975 */
    return 0;
 }
 fprintf(fd, "v {xschem version=%s file_version=%s}\n", XSCHEM_VERSION, XSCHEM_FILE_VERSION);
 fprintf(fd, "G { %.16g %.16g }\n", xctx->mousex_snap, xctx->mousey_snap);
 /* cross-view paste (doc/claude/specs/crossview_copy_paste.md): record the source view
  * type so merge_file can transform pins when pasting into the other view type. Comment
  * lines are discarded by every loader, so old readers are unaffected. */
 fprintf(fd, "#XSCHEM_CLIPBOARD_VIEW=%s\n", editing_symbol_view() ? "symbol" : "schematic");
 for(i=0;i<xctx->lastsel; ++i)
 {
   c = xctx->sel_array[i].col;n = xctx->sel_array[i].n;
   switch(xctx->sel_array[i].type)
   {
     case xTEXT:
      if(xctx->text[n].owner_pin_id) break; /* P1 S3: synthesized pin-name views never persist */
      fprintf(fd, "T ");
      save_ascii_string(xctx->text[n].txt_ptr,fd, 0);
      fprintf(fd, " %.16g %.16g %hd %hd %.16g %.16g ",
       xctx->text[n].x0, xctx->text[n].y0, xctx->text[n].rot, xctx->text[n].flip,
       xctx->text[n].xscale, xctx->text[n].yscale);
      save_ascii_string(xctx->text[n].prop_ptr,fd, 1);
     break;

     case ARC:
      fprintf(fd, "A %d %.16g %.16g %.16g %.16g %.16g ",
        c, xctx->arc[c][n].x, xctx->arc[c][n].y, xctx->arc[c][n].r,
       xctx->arc[c][n].a, xctx->arc[c][n].b);
      save_ascii_string(xctx->arc[c][n].prop_ptr,fd, 1);
     break;

     case xRECT:
      fprintf(fd, "B %d %.16g %.16g %.16g %.16g ", c,xctx->rect[c][n].x1, xctx->rect[c][n].y1,xctx->rect[c][n].x2,
       xctx->rect[c][n].y2);
      save_ascii_string(xctx->rect[c][n].prop_ptr,fd, 1);
     break;

     case POLYGON:
      fprintf(fd, "P %d %d ", c, xctx->poly[c][n].points);
      for(k=0; k<xctx->poly[c][n].points; ++k) {
        fprintf(fd, "%.16g %.16g ", xctx->poly[c][n].x[k], xctx->poly[c][n].y[k]);
      }
      save_ascii_string(xctx->poly[c][n].prop_ptr,fd, 1);
     break;

     case WIRE:
      fprintf(fd, "N %.16g %.16g %.16g %.16g ",xctx->wire[n].x1, xctx->wire[n].y1,
        xctx->wire[n].x2, xctx->wire[n].y2);
      save_ascii_string(xctx->wire[n].prop_ptr,fd, 1);
     break;

     case LINE:
      fprintf(fd, "L %d %.16g %.16g %.16g %.16g ", c,xctx->line[c][n].x1, xctx->line[c][n].y1,
       xctx->line[c][n].x2, xctx->line[c][n].y2 );
      save_ascii_string(xctx->line[c][n].prop_ptr,fd, 1);
     break;

     case ELEMENT:
      fprintf(fd, "C ");
      save_ascii_string(xctx->inst[n].name,fd, 0);
      fprintf(fd, " %.16g %.16g %hd %hd ",xctx->inst[n].x0, xctx->inst[n].y0,
        xctx->inst[n].rot, xctx->inst[n].flip );
      save_ascii_string(xctx->inst[n].prop_ptr,fd, 1);
     break;

     default:
     break;
   }
 }
 /* issue 1975: the write is checked (a full disk leaves a cut file that a paste would read) */
 if(ferror(fd)) ok = 0;
 if(fflush(fd)) ok = 0;
 if(fclose(fd)) ok = 0;
 if(!ok) {
   fprintf(errfp, "save_selection(): the write of %s failed\n", name);
   xunlink(name); /* issue 1975: a paste finds nothing, not a part of the selection */
   other_write_failed_alert(what == 1 ? "selection" : "clipboard", name);
 }
 if(what != 1) ++clip_serial; /* issue 2005: the clipboard is no longer what a cut of before wrote */
 return ok;
}

