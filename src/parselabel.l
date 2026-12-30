/* File: parselabel.l
 *
 * This file is part of XSCHEM,
 * a schematic capture and Spice/Vhdl/Verilog netlisting tool for circuit
 * simulation.
 * Copyright (C) 1998-2023 Stefan Frederik Schippers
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


%option never-interactive
%option noyywrap
%option noinput
%option nounput
%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <setjmp.h>

#define CAD_SPICE_NETLIST 1


static int parselabel_debug = 0;
#include "xschem.h"

/* DEAD BLOCK, KEPT COMMENTED: xschem.h (included above) declares all of these, so this
 * copy is not compiled and has not been since it was commented out. 1608 re-spells the
 * my_snprintf line to match util.h, because the stale `int`/`int` version was twice
 * reported as a live conflicting prototype by crews grepping the text without
 * depth-counting comments -- `gcc -E` of parselabel.c contains it zero times, and util.h
 * holds the program's only live declaration. Do not un-comment: util.h's declaration now
 * also carries __attribute__((format(printf,3,4))), which these copies do not, and two
 * disagreeing declarations of one function is undefined behaviour.
 *
 * MEASURED, so that nobody has to guess what un-commenting would cost:
 *   the WHOLE block does not build at all -- `extern int xctx;` conflicts with xschem.h's
 *     `Xschem_ctx *xctx` and `my_free`'s signature disagrees too (gcc: `conflicting types`);
 *   the my_snprintf line ALONE builds clean, and gives the program two declarations of one
 *     function, only one of which carries the format attribute;
 *   the OLD `int`/`int` spelling of that line is a hard compile error (`conflicting types for
 *     'my_snprintf'`, make rc 2).
 * The middle case is the plausible edit, and it is the one row S3 of
 * tests/headless/test_snprintf_fmt_1608.tcl now reddens on: S3 preprocesses this file and
 * requires EXACTLY ONE declaration of my_snprintf, carrying format(printf, 3, 4). Its first
 * version only counted declarations taking an `int size`, which the middle case does not have
 * and the third case could only ever have measured through a binary that had not been rebuilt.
extern int xctx;
extern int has_x;
extern FILE *errfp;
extern size_t my_strdup(int id, char **dest, const char *src);
extern void my_free(int id, void *ptr);
extern char bus_char[];
extern const char *tcleval(const char str[]);
extern void *my_malloc(int id, size_t size);
extern size_t my_snprintf(char *str, size_t size, const char *fmt, ...);
*/
#ifndef STRINGPTR
#define STRINGPTR
typedef struct          /* used in expandlabel.y */
{
 char *str;             /* label name */
 int m;                 /* label multiplicity, number of wires */
} Stringptr;
#endif
/* commented 20170412, fixes problems with older bison/flex versions */
/* #define YYPARSE_PARAM */
#include "expandlabel.h" /* Bison header file */

Stringptr dest_string={NULL,0};  /*19102004; */

/* issue 0182: set by the expandlabel_str*() helpers in expandlabel.y when a
 * sub-expression collapsed to nothing -- a re-multiplied zero-multiplicity list
 * ("2*(0*a)") or a bus range with a zero repetition count ("a[3:0:1:0]").
 * Cleared at the top of every expandlabel() call, so it describes the LAST
 * expansion only. It is deliberately NOT set for the long-standing degenerate
 * forms that already expand harmlessly ("0*a", "a*0", "0*a,b", ...) -- those are
 * legal input and must not be warned about. See doc/claude/issues/
 * 0182-expandlabel-zero-negative-multiplicity-crash.md */
int expandlabel_collapsed = 0;

/* issue 2404: where the parser gave THIS name up for a step of zero or below, or for more
 * names than its bound (expandlabel_refuse_step(), expandlabel_refuse_many() in
 * expandlabel.y): the line that says which and what to write instead. NULL for every other
 * name, a plain syntax error among them. Cleared at the top of every expandlabel() call. */
const char *expandlabel_why = NULL;

extern int yyparse(void) ;
extern int yylex();

/* issue 2412: the parser's box is HANDED to Tcl (expandlabel_box_post in xschem.tcl), which
 * raises it once the program is idle; it is not raised from here. A box runs the event
 * loop, and expandlabel() is called from the middle of work that is not to be entered a
 * second time: prepare_netlist_structs() had allocated the node names of the instances
 * when the box came up, a <Visibility> binding of the window under the box asked
 * net_hilight_has_animation(), whose scan called prepare_netlist_structs() again, and
 * delete_netlist_structs() freed those names under the first call (signal 11 at the second
 * netlist of a sheet with an instance name the parser cannot read). The text goes over as
 * a Tcl word of its own, so a brace in the name cannot end it. A name longer than
 * PARSER_BOX_NAME characters is cut in the box (never on the terminal): a box taller than
 * the screen cannot be answered with the pointer.
 * See doc/claude/issues/2412-second-netlist-with-an-unreadable-name-ends-the-program.md */
#define PARSER_BOX_NAME 400
static void expandlabel_box(const char *s, const char *why)
{
  char *msg = NULL;
  const char *sch = xctx->sch[xctx->currsch] ? xctx->sch[xctx->currsch] : "";
  const char *cut = "";
  size_t n = strlen(s), l, k;

  if(tcleval("info commands expandlabel_box_post")[0] == '\0') return;
  if(n > PARSER_BOX_NAME) { n = PARSER_BOX_NAME; cut = " ..."; }
  l = n + strlen(sch) + (why ? strlen(why) : 0) + 100;
  msg = my_malloc(_ALLOC_ID_, l);
  my_snprintf(msg, l, "Syntax error in identifier expansion: ");
  k = strlen(msg);
  memcpy(msg + k, s, n);
  my_snprintf(msg + k + n, l - k - n, "%s%s%s\nschematic:\n%s", cut, why ? "\n" : "", why ? why : "", sch);
  tcl_call("expandlabel_box_post", xctx->top_path[0] ? xctx->top_path : ".", msg, NULL);
  my_free(_ALLOC_ID_, &msg);
}

void clear_expandlabel_data(void)
{
  my_free(_ALLOC_ID_, &dest_string.str);
}

/* upstream ff88b2a1b: a parse error returns from yyparse() before the lexer
 * reaches <<EOF>>, so its start condition (parse_index, parse_mult, ...) would
 * leak into the NEXT expandlabel() call and mis-tokenize a valid label. */
void reset_lexer(void);

static void str_char_replace(char s[], char chr, char repl_chr)
{
     int i=0;
     while(s[i]!='\0')
     {
           if(s[i]==chr)
           {
               s[i]=repl_chr;
           }
           i++;
     }
}

/* issue 2413: A PIECE OF A NAME LONGER THAN THE LEXER TAKES ENDED THE PROGRAM.
 * The lexer copies every token (with what it reads ahead for it) into an array of YYLMAX
 * characters, and where one does not fit it calls its fatal error, which exits: `token too
 * large, exceeds YYLMAX`. Before it gets that far it has written one state for every
 * character of the token into a buffer sized for YY_BUF_SIZE characters, whatever the
 * length of the text: a longer token wrote past its end (signal 11).
 *
 * expandlabel() therefore asks expandlabel_token_too_long() first. The lexer counts the
 * end of the text in where a token runs up to it, so the shortest text that holds such a
 * token is one character shorter than the array: a text shorter than that is not looked
 * at. Any other is read ONCE by the lexer
 * alone, no parser behind it, with room for a state for every character of it
 * (parselabel_state_room()) and with the lexer's fatal error turned into a jump back here
 * (YY_FATAL_ERROR, parselabel_fatal()): the bound is the lexer's own, by the lexer's own
 * test, and no rule of the grammar is repeated here. Nothing of the parser is on the stack
 * at the jump, and every text the lexer allocated for a token is freed as it is read.
 * A name that holds such a token is answered as any name the parser cannot read
 * (expandlabel_refuse_long()). Outside this one read the fatal error is the lexer's own.
 * See doc/claude/issues/2413-a-piece-of-a-name-longer-than-the-lexer-takes.md */
static jmp_buf parselabel_jmp;
static int parselabel_jmp_armed = 0;
static void parselabel_fatal(const char *msg)
{
  if(parselabel_jmp_armed) longjmp(parselabel_jmp, 1);
  yy_fatal_error(msg);
}
#define YY_FATAL_ERROR(msg) parselabel_fatal(msg)

/* 1 where the lexer's buffer of states has room for a text of `len` characters: one state
 * before the first character, one for each, one where the text ends. */
static int parselabel_state_room(size_t len)
{
#ifdef YY_STATE_BUF_SIZE
  static size_t room = YY_BUF_SIZE + 2; /* what the lexer allocates for itself */
  yy_state_type *p;

  if(len + 2 <= room) return 1;
  p = (yy_state_type *)yyalloc((yy_size_t)((len + 2) * sizeof(yy_state_type)));
  if(!p) return 0;
  if(yy_state_buf) yyfree(yy_state_buf);
  yy_state_buf = p;
  room = len + 2;
#endif
  return 1;
}

static int expandlabel_token_too_long(const char *s)
{
  static YY_BUFFER_STATE buf; /* static: read again after the jump */
  size_t len = strlen(s);
  int tok, too_long = 0;

  if(len + 1 < YYLMAX) return 0;
  if(!parselabel_state_room(len)) return 1;
  buf = yy_scan_string(s);
  parselabel_jmp_armed = 1;
  if(setjmp(parselabel_jmp)) {
    too_long = 1;
  } else {
    while((tok = yylex())) {
      if(tok == B_NAME || tok == B_TRAILER || tok == B_LINE) my_free(_ALLOC_ID_, &yylval.ptr.str);
    }
  }
  parselabel_jmp_armed = 0;
  yy_delete_buffer(buf);
  reset_lexer();
  return too_long;
}

/* The line under the parser's word for such a name, and the parser's error raised as
 * yyerror() (expandlabel.y) raises it. The figure is written from the lexer's own. */
static void expandlabel_refuse_long(void)
{
  static char why[200];

  my_snprintf(why, sizeof(why), "One piece of this name (a word, a number, a run of spaces) is longer "
              "than the %d characters the parser takes. Write it shorter.", YYLMAX - 1);
  expandlabel_why = why;
  if(yyparse_error == 0) {
    yyparse_error = 1;
    dbg(0, "yyerror(): yyparse():%s\n", "a piece too long in identifier expansion");
    dbg(0, "    schematic: %s\n", xctx->sch[xctx->currsch]);
  }
}

void parse(const char *s)
{
  YY_BUFFER_STATE buf;
  buf=yy_scan_string(s);
  while(yylex()){
    fprintf(errfp, "token:|%s|\n", yytext);
  }
  yy_delete_buffer(buf);
}

const char *expandlabel(const char *s, int *m)
{
 YY_BUFFER_STATE buf;
 my_free(_ALLOC_ID_, &dest_string.str);     /* 30102004  delete 'memory' of previous execution */
 expandlabel_collapsed = 0;                 /* issue 0182: describes THIS expansion only */
 expandlabel_why = NULL;                    /* issue 2404: the same */

 if(!s) {
   *m = -1;
   return NULL;
 }
 if(parselabel_debug >= 3) fprintf(errfp, "expandlabel(): entering\n");
 if(!strpbrk(s, "*,.:") || s[0] == '$') { /* shortcut: nothing to parse / expand */
   *m = 1;
   my_strdup2(_ALLOC_ID_, &dest_string.str, s);
   if(xctx->netlist_type == CAD_SPICE_NETLIST && bus_char[0] && bus_char[1]) {
     str_char_replace(dest_string.str, '[', bus_char[0]);
     str_char_replace(dest_string.str, ']', bus_char[1]);
   }
   return dest_string.str;
 }
 if(expandlabel_token_too_long(s)) { /* issue 2413: the lexer would not come back */
   expandlabel_refuse_long();
 } else {
   buf=yy_scan_string(s);
   yyparse();
   yy_delete_buffer(buf);
 }
 /* After ANY failed parse, not only the first one: yyparse_error stays -1 after
  * the first error (one message per netlist run), so gating this on the
  * error-message branch would leave every later failure's state in place. */
 reset_lexer();
 if(yyparse_error==1) {
   const char *why = expandlabel_why; /* issue 2404: one more line where the parser has a reason */
   yyparse_error = -1;
   fprintf(errfp, "syntax error in %s\n", s);
   if(why) fprintf(errfp, "  %s\n", why);
   if(has_x) expandlabel_box(s, why); /* issue 2412: handed over, raised when idle */
 }
 if(parselabel_debug >= 3)
   fprintf(errfp, "expandlabel(): returning %s  from %s mult=%d\n",dest_string.str, s, dest_string.m);
 if(dest_string.str) {
   *m = dest_string.m;
   if(xctx->netlist_type == CAD_SPICE_NETLIST && bus_char[0] && bus_char[1]) {
     str_char_replace(dest_string.str, '[', bus_char[0]);
     str_char_replace(dest_string.str, ']', bus_char[1]);
   }
 } else {
   *m=-1;
   dest_string.m = -1;
   my_strdup2(_ALLOC_ID_, &dest_string.str, s);
 }
 return dest_string.str;
}


%}
/*
   Lexical analyzer
*/

%x parse_index
%x parse_trailer
%x parse_mult

SP [ \t\n]*
NOTSP [^ \t\n]
INT -?[0-9]+
DDOT {SP}".."{SP}
CLN {SP}":"{SP}
MULTIP {SP}"*"{SP}
LAB [-(a-zA-Z_%$~"+#!/\\<>]
LAB_NODASH [(a-zA-Z_%$~"+#!/\\<>]
  /* includes numbers */
LAB_NUM [-a-zA-Z_%$~"+#!/\\<>0-9]
  /* includes numbers and space and *+(). */
IDX_LAB_NUM_SP [-a-zA-Z_%$~"#!/\\<> \t\n0-9*+().]
  /* identifier, may start with a number */
IDX_ID_N ({LAB_NUM}+({IDX_LAB_NUM_SP}*{LAB_NUM})*)
  /* identifier, not starting with a number */
IDX_ID (-?{LAB_NODASH}+{IDX_LAB_NUM_SP}*)
  /* includes numbers and space and +().  and :*/
LAB_NUM_SP [-a-zA-Z_%$~"#!:/\\<> \t\n0-9+().]
  /* identifier, may start with a number */
ID_NUM ({LAB_NUM}+({LAB_NUM_SP}*{LAB_NUM})*\??)
  /* identifier, not starting with a number */
ID ({LAB}+{LAB_NUM_SP}*\??)
  /* ~#diUV=9_(\#-hgvUY=) */
ID_EXT_PARENTHESIS ([-~"#+/=_a-zA-Z][-#!@\\/:.=_+a-zA-Z0-9]*\([-~"#!@\\/:.=_+a-zA-Z0-9]*\))

%%
  /* this action resets initial condition at start of line. This is extremely useful if previously lexer
   * bailed out in the middle of some non INITIAL start condition due to yyparse() syntax errors */
<parse_mult,parse_index>^.           {
                          if(parselabel_debug >= 3) fprintf(errfp, "yylex(): matched: ^[^*] |%s|, push back\n",yytext);
                          yyless(0);    /* push entire token back to input */
                          BEGIN(INITIAL); /* reset parser */
                         }

<parse_mult>{
  /* postfix multiplier */
{INT}                   {
                          sscanf(yytext, "%d",&yylval.val);
                          if(parselabel_debug >= 3) fprintf(errfp, "yylex(): postmult B_NUM: |%s|\n", yytext);
                          BEGIN(INITIAL);
                          return B_NUM;
                        }
}  /* end <parse_mult> */



<parse_trailer>{
  /* recognize characters after a bus label: AA[33:31]_xx  --> _xx */
{IDX_ID_N}		{
                          yylval.ptr.str=NULL;/*19102004 */
                          my_strdup(_ALLOC_ID_, &yylval.ptr.str, yytext); /* freed after use in expandlabel.y */
                          if(parselabel_debug >= 3) fprintf(errfp, "yylex(): B_TRAILER: |%s|\n", yytext);
                          BEGIN(INITIAL);
                          return B_TRAILER;
			}
}

  /* node indexes: "3:2" "5:1:2" "5..1" "7..1..2" "b:a" "c:b:a" .... */
<parse_index>{
{INT}                   {
                          sscanf(yytext, "%d",&yylval.val);
                          if(parselabel_debug >= 3) fprintf(errfp, "yylex(): B_IDXNUM: |%s|\n", yytext);
                          return B_IDXNUM;
                        }
{DDOT}                  {
                          if(parselabel_debug >= 3) fprintf(errfp, "yylex(): B_DOUBLEDOT: |%s|\n", yytext);
                          return B_DOUBLEDOT;
                        }

  /* end vector node index "...]" followed by trailing chars (excluding , and *) : A[33:31]_xx */
\]/[^*,)]		{

                          if(parselabel_debug >= 3) fprintf(errfp, "yylex(): close bracket2: %s\n", yytext);
                          BEGIN(parse_trailer);
                          return yytext[0];
			}

  /* end vector node index "...]" */
\]                      {
                          if(parselabel_debug >= 3) fprintf(errfp, "yylex(): close bracket1: %s\n", yytext);
                          BEGIN(INITIAL);
                          return yytext[0];
                        }
{NOTSP}                 {
                          if(parselabel_debug >= 3) fprintf(errfp, "yylex(): idx character: |%s|\n", yytext);
                          return yytext[0];
                        }
  /* recognize AA[aa:bb:33] or AA[33:cc:dd] or AA[aa..bb..11] .... */
({IDX_ID}{DDOT}{IDX_ID_N}{DDOT}{IDX_ID_N})|({IDX_ID_N}{DDOT}{IDX_ID}{DDOT}{IDX_ID_N})|({IDX_ID_N}{DDOT}{IDX_ID_N}{DDOT}{IDX_ID}) {
                          yylval.ptr.str=NULL;
                          my_strdup(_ALLOC_ID_, &yylval.ptr.str, yytext);
                          if(parselabel_debug >= 3) fprintf(errfp, "yylex(): B_NAME3: |%s|\n", yytext);
                          return B_NAME;
                        }

({IDX_ID}{CLN}{IDX_ID_N}{CLN}{IDX_ID_N})|({IDX_ID_N}{CLN}{IDX_ID}{CLN}{IDX_ID_N})|({IDX_ID_N}{CLN}{IDX_ID_N}{CLN}{IDX_ID}) {
                          yylval.ptr.str=NULL;
                          my_strdup(_ALLOC_ID_, &yylval.ptr.str, yytext);
                          if(parselabel_debug >= 3) fprintf(errfp, "yylex(): B_NAME2: |%s|\n", yytext);
                          return B_NAME;
                        }

  /* recognize AA[width-1:0], AA[0:width-1], AA[width-1..4], AA[3..width+3], AA[aa:bb] AA[aa..bb] */
({IDX_ID}{CLN}{IDX_ID_N})|({IDX_ID_N}{CLN}{IDX_ID})|({IDX_ID}{DDOT}{IDX_ID_N})|({IDX_ID_N}{DDOT}{IDX_ID}) {
                          yylval.ptr.str=NULL;
                          my_strdup(_ALLOC_ID_, &yylval.ptr.str, yytext);
                          if(parselabel_debug >= 3) fprintf(errfp, "yylex(): B_NAME1: |%s|\n", yytext);
                          return B_NAME;
                        }
}  /* end <parse_index> */

  /* a comment, return as LINE token */
^\*.*                   {
                          yylval.ptr.str=NULL; /*19102004 */
                          if(parselabel_debug >= 3) fprintf(errfp, "yylex(): B_LINE: |%s|\n",yytext);
                          my_strdup(_ALLOC_ID_, &yylval.ptr.str, yytext); /* freed after use in expandlabel.y */
                          BEGIN(INITIAL);
                          return B_LINE;
                        }
  /* prefix multiplier */
{INT}/{MULTIP}          {
                          sscanf(yytext, "%d",&yylval.val);
                          if(parselabel_debug >= 3) fprintf(errfp, "yylex(): premult B_NUM: |%s|\n", yytext);
                          BEGIN(INITIAL);
                          return B_NUM;
                        }
  /* a number: if not a multiplier nor a node index return as a node name */
{INT}                   {
                          yylval.ptr.str=NULL;
                          my_strdup(_ALLOC_ID_, &yylval.ptr.str, yytext);
                          if(parselabel_debug >= 3) fprintf(errfp, "yylex(): B_NAME4: |%s|\n", yytext);
                          BEGIN(INITIAL);
                          return B_NAME;
                        }
{SP}                    {
                          if(parselabel_debug >= 3) fprintf(errfp, "yylex(): skipping: |%s|\n", yytext);
                        }
  /* comma separator between nodes: chop spaces "a,b ,  c" */
{SP},{SP}               {
                          yylval.val=',';
                          if(parselabel_debug >= 3) fprintf(errfp, "yylex(): comma: |%s|\n", yytext);
                          BEGIN(INITIAL);
                          return ',';
                        }

  /* recognize the most esotheric identifiers */
{ID_NUM}|{ID_EXT_PARENTHESIS} {
                          yylval.ptr.str=NULL;/*19102004 */
                          my_strdup(_ALLOC_ID_, &yylval.ptr.str, yytext); /* freed after use in expandlabel.y */
                          if(parselabel_debug >= 3) fprintf(errfp, "yylex(): B_NAME0: |%s|\n", yytext);
                          BEGIN(INITIAL);
                          return B_NAME;
                        }
  /* start vector node index: "aa[" */
\[                      {
                          if(parselabel_debug >= 3) fprintf(errfp, "yylex(): open bracket: %s\n", yytext);
                          BEGIN(parse_index);
                          return yytext[0];
                        }
  /* "*(aa,bb,cc)" or "*aaa" prefix multiplication*/
{SP}\*{SP}/({ID}|[(])   {
                          if(parselabel_debug >= 3) fprintf(errfp, "yylex(): pre *: |%s|\n", yytext);
                          BEGIN(INITIAL);
                          return '*';
                        }
  /* "*16" postfix multiplication */
{MULTIP}/{INT}          {
                          if(parselabel_debug >= 3) fprintf(errfp, "yylex(): post *: |%s|\n", yytext);
                          BEGIN(parse_mult);
                          return '*';
                        }
{NOTSP}                 {
                          if(parselabel_debug >= 3) fprintf(errfp, "yylex(): character: |%s|\n", yytext);
                          BEGIN(INITIAL);
                          return yytext[0];
                        }

<*><<EOF>>              {
                          BEGIN(INITIAL);
                          return 0;
                        }
%%

void reset_lexer(void)
{
  YY_FLUSH_BUFFER;
  BEGIN(INITIAL);
}
