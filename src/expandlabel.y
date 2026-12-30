/* File: expandlabel.y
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

/* label parser */

%{
#include <ctype.h>
#include <string.h>
#include <stdio.h>
#include <stdlib.h>
#include "xschem.h"

static int dbg_var=3;
#ifndef STRINGPTR
#define STRINGPTR
typedef struct          /* used in expandlabel.y */
{
 char *str;             /* label name */
 int m;                /* label multiplicity, number of wires */
} Stringptr;
#endif

#define YYERROR_VERBOSE
#define INITIALIDXSIZE 8

extern Stringptr dest_string; /* 20140108 */
extern int expandlabel_collapsed; /* issue 0182, defined in parselabel.l */
extern const char *expandlabel_why; /* issue 2404, defined in parselabel.l */
static int idxsize=INITIALIDXSIZE;
extern int yylex();
/*
extern FILE *errfp;
extern void *my_malloc(int id, size_t size);
extern void my_free(int id, void *ptr);
extern void my_realloc(int id, void *ptr,size_t size);
extern size_t my_strdup(int id, char **dest, const char *src);
extern int debug_var;
extern void dbg(int level, char *fmt, ...);
extern size_t my_snprintf(char *str, size_t size, const char *fmt, ...);
extern int yyparse_error;
*/


static void yyerror (const char *s)  /* Called by yyparse on error */
{
  { extern int yynerrs; yynerrs++; } /* issue 2411: an error called by hand (a negative multiplier) counts, for `xschem expandlabel_why` */
  if(yyparse_error == 0 ) {
    yyparse_error = 1;
    dbg(0, "yyerror(): yyparse():%s\n", s);
    dbg(0, "    schematic: %s\n", xctx->sch[xctx->currsch]);
  }
}

static char *expandlabel_strdup(char *src)
{
 char *ptr;
 if(src==NULL || src[0]=='\0') {
   ptr=NULL;
   my_strdup(_ALLOC_ID_, &ptr,"");
   return ptr;
 }
 else
 {
  ptr=NULL;
  my_strdup(_ALLOC_ID_, &ptr,src);
  dbg(3, "expandlabel_strdup(): duplicated %lu string %s\n",(unsigned long)ptr,src);
  return ptr;
 }
}

static char *expandlabel_strcat(char *s1, char *s2)
/* concatenates s1 and s2, with c in between */
{
 size_t l1=0,l2=0;
 char *res;

 if(s1) l1=strlen(s1);
 if(s2) l2=strlen(s2);
 res=my_malloc(_ALLOC_ID_, l1+l2+1); /* 2 strings plus '\0' */
 if(s1) memcpy(res, s1, l1);
 if(s2) memcpy(res + l1 , s2, l2+1);
 else   memcpy(res + l1 , "", 1);
 return res;
}

static char *expandlabel_strcat_char(char *s1, char c, char *s2)
/* concatenates s1 and s2, with c in between */
{
 size_t l1=0,l2=0;
 char *res;

 if(s1) l1=strlen(s1);
 if(s2) l2=strlen(s2);
 res=my_malloc(_ALLOC_ID_, l1+l2+2); /* 2 strings plus 'c' and '\0' */
 if(s1) memcpy(res, s1, l1);
 res[l1] = c;
 if(s2) memcpy(res + l1 + 1, s2, l2+1);
 else   memcpy(res + l1 + 1, "", 1);
 return res;
}
/* */
/* example: */
/* if n==3 and s="a,b,c" return "a,a,a,b,b,b,c,c,c" */
/* */
static char *expandlabel_strmult2(int n, char *s)
/* if n==0 returns "\0" */
{
 register int i;
 register size_t len;
 register char *pos,*prev;
 char *str, *ss;

 dbg(3, "expandlabel_strmult2(): n=%d s=%s\n", n, s ? s : "<NULL>");
 /* issue 0182 rule 2: a negative multiplier is a typo, not a zero-width bus.
  * Take the existing syntax-error path (yyparse_error), which parselabel.l:128
  * turns into the usual "syntax error in <label>" message + dialog. Unreachable
  * through today's lexer -- "a*-1" tokenises as `list '*' list` and is already a
  * syntax error -- but guarded so the (len+1)*n huge-allocation cannot return. */
 if(n<0) { yyerror("negative multiplier in identifier expansion"); return NULL; }
 if(n==0) return expandlabel_strdup(""); /* -> NULL: my_strdup() NULLs dest for "" */
 /* issue 0182 rule 1: a zero-multiplicity sub-expression is a NULL list string.
  * Propagate the NULL instead of strlen()ing it; parselabel.l:150-153 then hands
  * back the original label text with *m == -1, exactly as "0*a" already does. */
 if(!s) { expandlabel_collapsed = 1; return NULL; }
 len=strlen(s);
 prev=s;
 ss = str=my_malloc(_ALLOC_ID_,  (len+1)*n);
 str[0]='\0';
 for(pos=s;pos<=s+len;pos++) {
   if(*pos==',' || *pos=='\0') {
     for(i=0;i<n;i++) {
       memcpy(ss, prev, pos-prev); /* 20180923 */
       if(i == n - 1 && *pos == '\0') {
         ss[pos - prev] = '\0';
       } else {
         ss[pos - prev] = ',';
       }
       ss += pos-prev+1; /* 20180923 */
     }
     /* if(*pos==',') strcat(str,","); */
     prev=pos+1;
   }
 }
 return str;
}

/* */
/* example: */
/* if n==3 and s="a,b,c" return "a,b,c,a,b,c,a,b,c" */
/* */
static char *expandlabel_strmult(int n, char *s)
/* if n==0 returns "\0" */
{
 register int i;
 register size_t len;
 register char *pos;
 char *str;

 /* issue 0182: see expandlabel_strmult2() for both guards. This is the reachable
  * one -- "-1*a" does tokenise as B_NUM '*' list. */
 if(n<0) { yyerror("negative multiplier in identifier expansion"); return NULL; }
 if(n==0) return expandlabel_strdup(""); /* -> NULL: my_strdup() NULLs dest for "" */
 if(!s) { expandlabel_collapsed = 1; return NULL; }
 len=strlen(s);
 str=pos=my_malloc(_ALLOC_ID_,  (len+1)*n);
 for(i=1;i<=n;i++)
 {
  /* strcpy(pos,s); */
  memcpy(pos, s, len); /* 20180923 */
  pos[len]=',';
  pos+=len+1;
 }
 *(pos-1)='\0';
 return str;
}


/* issue 0182 rule 1: in the four expandlabel_strbus*() below n[0] is the element
 * count, and a bus range with a zero (or negative) repetition count --
 * "a[3:0:1:0]", "a[3:0:1:-1]" -- leaves it at 0. The tail sprintf() then reads
 * n[i] with i == 1 (never assigned) and writes through a res that my_realloc()
 * has just FREED to NULL for a size-0 request (util.c:907-910). Each returns
 * NULL for that case so the collapse propagates exactly like "0*a" does. */

static char *expandlabel_strbus_suffix(char *s, int *n, char *suffix)
{
 int i,l;
 int tmplen;
 char *res=NULL;
 char *tmp=NULL;
 if(!s || n[0] < 1) { expandlabel_collapsed = 1; return NULL; }
 my_realloc(_ALLOC_ID_, &res, n[0] * (strlen(s) + strlen(suffix) + 30));
 my_realloc(_ALLOC_ID_, &tmp, strlen(s) + strlen(suffix) + 30);
 l=0;
 for(i=1;i<n[0];i++)
 {
  tmplen = sprintf(tmp, "%s[%d]%s,", s, n[i], suffix);
  /* strcpy(res+l,tmp); */
  memcpy(res+l,tmp, tmplen+1); /* 20180923 */
  l+=tmplen;
 }
 my_free(_ALLOC_ID_, &tmp);
 sprintf(res+l, "%s[%d]%s", s, n[i], suffix);
 return res;
}

static char *expandlabel_strbus(char *s, int *n)
{
 int i,l;
 int tmplen;
 char *res=NULL;
 char *tmp=NULL;
 if(!s || n[0] < 1) { expandlabel_collapsed = 1; return NULL; }
 my_realloc(_ALLOC_ID_, &res, n[0]*(strlen(s)+20));
 my_realloc(_ALLOC_ID_, &tmp, strlen(s)+30);
 l=0;
 for(i=1;i<n[0];i++)
 {
  tmplen = sprintf(tmp, "%s[%d],", s, n[i]);
  /* strcpy(res+l,tmp); */
  memcpy(res+l,tmp, tmplen+1); /* 20180923 */
  l+=tmplen;
 }
 my_free(_ALLOC_ID_, &tmp);
 sprintf(res+l, "%s[%d]", s, n[i]);
 return res;
}

/* issue 2404: the most names one identifier expands to. A range, a repeat, a multiplier or a
 * list that would hold more is answered as a name that cannot be read (yyerror(), then
 * YYABORT) BEFORE anything is allocated for it: `a[400000000..0]`, a slip of the hand, took
 * all the memory there is. See doc/claude/issues/2404-the-label-parser-ends.md */
#define EXPANDLABEL_MAXNAMES 65536

/* issue 2404: the two reasons a rule below gives a name up for. Each leaves in
 * expandlabel_why the line that expandlabel() (parselabel.l) puts under its word for a name
 * it cannot read, on the terminal and in its box: which of the two it is and what to write
 * instead. The bound's figure is written from the #define. A plain syntax error leaves no
 * such line and keeps the text it had. */
static void expandlabel_refuse_step(void)
{
 expandlabel_why = "The step of a range, its third number, is zero or below here. "
                   "Write a step of 1 or more (a[6..0..2] is a6,a4,a2,a0), or leave the step out.";
 yyerror("a step of zero or below in identifier expansion");
}

static void expandlabel_refuse_many(void)
{
 static char why[200];

 my_snprintf(why, sizeof(why), "This would expand to more than %d names. "
             "Write a shorter range or a smaller multiplier.", EXPANDLABEL_MAXNAMES);
 expandlabel_why = why;
 yyerror("too many names in identifier expansion");
}

/* issue 2404: how many indices the range `from` to `to` by `step`, the whole `reps` times,
 * adds to the `have` that are there. Answers -1, the parser's error raised, where the step
 * is zero or below (the stepped loops below never ended on one, in either direction) or
 * where the indices would be more than EXPANDLABEL_MAXNAMES. Every loop of the index rules
 * is entered with a count this function gave, and a stepped one runs that many times. */
static int expandlabel_range_count(int from, int to, int step, int reps, int have)
{
 unsigned int span, n;

 if(step <= 0) {
   expandlabel_refuse_step();
   return -1;
 }
 if(reps <= 0) return 0;
 span = to >= from ? (unsigned int)to - (unsigned int)from : (unsigned int)from - (unsigned int)to;
 n = span / (unsigned int)step; /* one less than the indices of one repetition */
 if(have < 0 || have > EXPANDLABEL_MAXNAMES || n >= EXPANDLABEL_MAXNAMES ||
    (unsigned int)reps > (EXPANDLABEL_MAXNAMES - (unsigned int)have) / (n + 1)) {
   expandlabel_refuse_many();
   return -1;
 }
 return (int)((n + 1) * (unsigned int)reps);
}

/* issue 2404: the names a list's text holds: one more than its commas, none for no text.
 * The multiplicity `m` is not that number where an index is a parameter: `a[w-1:0]` counts
 * -1 there, so `a[w-1:0],b` counts 0 and would pass any test made on `m`. */
static size_t expandlabel_names(const char *s)
{
 size_t n = 1;

 if(!s) return 0;
 for(; *s; s++) if(*s == ',') n++;
 return n;
}

/* issue 2404: 1, the parser's error raised, where `n` times the list `s` would hold more
 * than EXPANDLABEL_MAXNAMES names. A list of no text (a collapsed one, issue 0182) and a
 * multiplier of zero or below are not this function's: they go on as they did. */
static int expandlabel_mult_too_many(int n, const char *s)
{
 if(n <= 0 || !s) return 0;
 if(n <= EXPANDLABEL_MAXNAMES && expandlabel_names(s) <= (size_t)(EXPANDLABEL_MAXNAMES / n)) return 0;
 expandlabel_refuse_many();
 return 1;
}

/* issue 2404: 1, the parser's error raised, where the two lists joined would hold more
 * than EXPANDLABEL_MAXNAMES names. Two texts that are together shorter than twice the bound
 * are joined without a count: two strlen() and nothing more. Where every name has a
 * character, a name and its comma are two characters at least and such a join is inside
 * the bound. Names of no characters (a list that collapsed, issue 0182) are not: a join of
 * those passes here with more names than the bound. It holds no more names than a text
 * that short has commas, and it ends. */
static int expandlabel_join_too_many(const char *s1, const char *s2)
{
 size_t l1 = s1 ? strlen(s1) : 0, l2 = s2 ? strlen(s2) : 0;

 if(l1 + l2 < 2 * (size_t)EXPANDLABEL_MAXNAMES) return 0;
 if(expandlabel_names(s1) + expandlabel_names(s2) <= (size_t)EXPANDLABEL_MAXNAMES) return 0;
 expandlabel_refuse_many();
 return 1;
}

static void check_idx(int **ptr,int n)
{
 if(n>=idxsize)
 {
  while(idxsize <= n) idxsize*=2;
  dbg(3, "check_idx(): reallocating idx array: idxsize=%d, n=%d\n",idxsize, n);
  my_realloc(_ALLOC_ID_, ptr, idxsize*sizeof(int));
 }
}

static char *expandlabel_strbus_nobracket(char *s, int *n)
{
 int i,l;
 int tmplen;
 char *res=NULL;
 char *tmp=NULL;
 if(!s || n[0] < 1) { expandlabel_collapsed = 1; return NULL; }
 my_realloc(_ALLOC_ID_, &res, n[0]*(strlen(s)+20));
 my_realloc(_ALLOC_ID_, &tmp, strlen(s)+30);
 l=0;
 for(i=1;i<n[0];i++)
 {
  tmplen = sprintf(tmp, "%s%d,", s, n[i]);
  /* strcpy(res+l,tmp); */
  memcpy(res+l,tmp, tmplen+1);
  l+=tmplen;
 }
 my_free(_ALLOC_ID_, &tmp);
 sprintf(res+l, "%s%d", s, n[i]);
 return res;
}

static char *expandlabel_strbus_nobracket_suffix(char *s, int *n, char *suffix)
{
 int i,l;
 int tmplen;
 char *res=NULL;
 char *tmp=NULL;
 if(!s || n[0] < 1) { expandlabel_collapsed = 1; return NULL; }
 my_realloc(_ALLOC_ID_, &res, n[0] * (strlen(s) + strlen(suffix) + 30));
 my_realloc(_ALLOC_ID_, &tmp, strlen(s) + strlen(suffix) + 30);
 l=0;
 for(i=1;i<n[0];i++)
 {
  tmplen = sprintf(tmp, "%s%d%s,", s, n[i], suffix);
  /* strcpy(res+l,tmp); */
  memcpy(res+l,tmp, tmplen+1);
  l+=tmplen;
 }
 my_free(_ALLOC_ID_, &tmp);
 sprintf(res+l, "%s%d%s", s, n[i], suffix);
 return res;
}

%}


%union{
int   val;  /* For returning numbers.*/
Stringptr ptr;  /* strings, that is, identifiers */
char * str;
int  *idx;  /* for bus index & bus index ranges */
}

/* BISON Declarations: terminal tokens*/
%token <val> B_NUM
%token <val> B_CAR
%token <val> B_IDXNUM
%token <val> B_DOUBLEDOT
%token <str> B_NAME
%token <str> B_TRAILER
%token <str> B_LINE
/* BISON Declarations: non terminal symbols*/
%type <ptr> list
%type <idx> index
%type <idx> index_nobracket

/* issue 2404: what the parser's stack still holds when a parse is given up (YYABORT in a
 * rule below, or a syntax error) is freed here: a name, a trailer, an index array, a list's
 * text. Without these the name before a refused range stayed allocated, as the name before
 * any syntax error did. The symbols of the rule that gives up are not the stack's: that rule
 * frees its own. An index given up may have grown idxsize: it starts again. */
%destructor { my_free(_ALLOC_ID_, &$$); } <str>
%destructor { my_free(_ALLOC_ID_, &$$); idxsize=INITIALIDXSIZE; } <idx>
%destructor { my_free(_ALLOC_ID_, &$$.str); } <ptr>

/* operator precedences (bottom = highest)  and associativity  */
%left B_TRAILER
%left B_NAME
%left B_DOUBLEDOT
%left ':'
%left B_CAR
%left ','
%left '*'

/* Grammar follows */
%%


line:    /* empty */
         | list         {
                         dbg(dbg_var, "yyparse(): list, dest_string.str=%s\n", $1.str);
                         my_strdup(_ALLOC_ID_,  &(dest_string.str),$1.str);
                         my_free(_ALLOC_ID_, &$1.str);
                         dest_string.m=$1.m;
                        }
;
list:     B_NAME        {
                         dbg(dbg_var, "yyparse(): B_NAME, $1=%s\n", $1);
                         $$.str = expandlabel_strdup($1);
                         my_free(_ALLOC_ID_, &$1);
                         $$.m = 1;
                        }
        | B_LINE        {
                         dbg(dbg_var, "yyparse(): B_LINE\n");
                         $$.str = expandlabel_strdup($1); /* prima era =$1 */
                         my_free(_ALLOC_ID_, &$1);
                         $$.m = 1;
                        }
        | list B_NAME   {
                         dbg(dbg_var, "yyparse(): list B_NAME, $2=%s\n", $2);
                         $$.str = expandlabel_strcat($1.str, $2);
                         my_free(_ALLOC_ID_, &$1.str);
                         my_free(_ALLOC_ID_, &$2);
                         $$.m = $1.m;
                        }
        | list '*' B_NUM
                        {
                         dbg(dbg_var, "yyparse(): list * B_NUM\n");
                         dbg(dbg_var, "yyparse(): |%s| %d \n",$1.str,$3);
                         if(expandlabel_mult_too_many($3, $1.str)) {
                           my_free(_ALLOC_ID_, &$1.str);
                           YYABORT;
                         }
                         $$.str=expandlabel_strmult2($3,$1.str);
                         dbg(dbg_var, "yyparse(): |%s|\n",$$.str);
                         $$.m = $3 * $1.m;
                         my_free(_ALLOC_ID_, &$1.str);
                        }
        | B_NUM '*' list
                        {
                         dbg(dbg_var, "yyparse(): B_NUM * list\n");
                         if(expandlabel_mult_too_many($1, $3.str)) {
                           my_free(_ALLOC_ID_, &$3.str);
                           YYABORT;
                         }
                         $$.str=expandlabel_strmult($1,$3.str);
                         $$.m = $1 * $3.m;
                         my_free(_ALLOC_ID_, &$3.str);
                        }
        | list ',' list {
                         dbg(dbg_var, "yyparse(): list , list\n");
                         if(expandlabel_join_too_many($1.str, $3.str)) {
                           my_free(_ALLOC_ID_, &$1.str);
                           my_free(_ALLOC_ID_, &$3.str);
                           YYABORT;
                         }
                         $$.str=expandlabel_strcat_char($1.str, ',', $3.str);
                         $$.m = $1.m + $3.m;
                         my_free(_ALLOC_ID_, &$1.str);
                         my_free(_ALLOC_ID_, &$3.str);
                        }
        | list B_CAR list
                        {
                         dbg(dbg_var, "yyparse(): list B_CAR list\n");
                         if(expandlabel_join_too_many($1.str, $3.str)) {
                           my_free(_ALLOC_ID_, &$1.str);
                           my_free(_ALLOC_ID_, &$3.str);
                           YYABORT;
                         }
                         $$.str=expandlabel_strcat_char($1.str, (char)$2, $3.str);
                         $$.m = $1.m + $3.m;
                         my_free(_ALLOC_ID_, &$1.str);
                         my_free(_ALLOC_ID_, &$3.str);
                        }
        | '(' list ')'  {
                         dbg(dbg_var, "yyparse(): ( list )\n");
                         $$=$2;
                        }
        | B_NAME  '[' B_NAME  ']'
                        {
                         size_t size = strlen($1) + strlen($3) + 3;
                         dbg(dbg_var, "yyparse(): B_NAME [ B_NAME ] , $1=%s $3=%s\n", $1, $3);
                         $$.str = my_malloc(_ALLOC_ID_, size);
                         $$.m=-1;
                         my_snprintf($$.str, size, "%s[%s]", $1, $3);
                         my_free(_ALLOC_ID_, &$1);
                         my_free(_ALLOC_ID_, &$3);
                        }
        | B_NAME  '[' index  ']'
                        {
                         dbg(dbg_var, "yyparse(): B_NAME [ index ] , $1=%s $3=%d\n", $1, $3[0]);
                         $$.str=expandlabel_strbus($1,$3);
                         my_free(_ALLOC_ID_, &$1);
                         $$.m=$3[0];
                         my_free(_ALLOC_ID_, &$3);
                         idxsize=INITIALIDXSIZE;
                        }
        | B_NAME  '[' index  ']' B_TRAILER
                        {
                         dbg(dbg_var, "yyparse(): B_NAME [ index ] B_NAME, $1=%s $3=%d, $5=%s\n", $1, $3[0], $5);
                         $$.str=expandlabel_strbus_suffix($1, $3, $5);
                         my_free(_ALLOC_ID_, &$1);
                         my_free(_ALLOC_ID_, &$5);
                         $$.m=$3[0];
                         my_free(_ALLOC_ID_, &$3);
                         idxsize=INITIALIDXSIZE;
                        }

        | B_NAME  '[' index_nobracket  ']'
                        {
                         dbg(dbg_var, "yyparse():  B_NAME [ index_nobracket ] $1=%s $3=%d\n",$1, $3[0]);
                         $$.str=expandlabel_strbus_nobracket($1,$3);
                         my_free(_ALLOC_ID_, &$1);
                         $$.m=$3[0];
                         my_free(_ALLOC_ID_, &$3);
                         idxsize=INITIALIDXSIZE;
                        }
        | B_NAME  '[' index_nobracket  ']' B_TRAILER
                        {
                         dbg(dbg_var, "yyparse():  B_NAME [ index_nobracket ] $1=%s $3=%d, $5=%s\n",$1, $3[0], $5);
                         $$.str=expandlabel_strbus_nobracket_suffix($1, $3, $5);
                         my_free(_ALLOC_ID_, &$1);
                         my_free(_ALLOC_ID_, &$5);
                         $$.m=$3[0];
                         my_free(_ALLOC_ID_, &$3);
                         idxsize=INITIALIDXSIZE;
                        }

;
index:    B_IDXNUM ':' B_IDXNUM ':' B_IDXNUM ':' B_IDXNUM
                        {
                         /* start : end : extend : repetitions */
                         int r, i, sign, offset;
                         if(expandlabel_range_count($1, $3, 1, $7, 0) < 0) YYABORT;
                         sign = XSIGN($3-$1);
                         $$=my_malloc(_ALLOC_ID_, idxsize*sizeof(int));
                         $$[0]=0;
                         offset = 0;
                         for(r=0; r < $7; r++) {
                           for(i = $1;; i += sign) {
                             ++$$[0]; check_idx(&$$, $$[0]);
                             $$[$$[0]] = i + offset;
                             if(i == $3) break;
                           }
                           offset += $5;
                         }
                        }
        | B_IDXNUM ':' B_IDXNUM ':' B_IDXNUM
                        {
                         int i, k, count;
                         int sign;

                         count = expandlabel_range_count($1, $3, $5, 1, 0);
                         if(count < 0) YYABORT;
                         sign = $3 < $1 ? -1 : 1;
                         $$=my_malloc(_ALLOC_ID_, idxsize*sizeof(int));
                         $$[0]=0;
                         for(i=$1, k=1;;i+=sign*$5, k++)
                         {
                          ++$$[0]; check_idx(&$$, $$[0]);
                          $$[$$[0]]=i;
                          if(k >= count) break;
                         }
                        }
        | B_IDXNUM ':' B_IDXNUM
                        {
                         int i;
                         if(expandlabel_range_count($1, $3, 1, 1, 0) < 0) YYABORT;
                         $$=my_malloc(_ALLOC_ID_, idxsize*sizeof(int));
                         $$[0]=0;
                         for(i=$1;;i+=XSIGN($3-$1))
                         {
                          ++$$[0]; check_idx(&$$, $$[0]);
                          $$[$$[0]]=i;
                          if(i==$3) break;
                         }
                        }
        | B_IDXNUM      {
                         $$=my_malloc(_ALLOC_ID_, idxsize*sizeof(int));
                         $$[0]=0;
                          ++$$[0]; check_idx(&$$, $$[0]);
                         $$[$$[0]]=$1;
                        }
        | index ',' B_IDXNUM ':' B_IDXNUM ':' B_IDXNUM ':' B_IDXNUM
                        {
                         /* start : end : extend : repetitions */
                         int r, i, sign, offset;
                         if(expandlabel_range_count($3, $5, 1, $9, $1[0]) < 0) {
                           my_free(_ALLOC_ID_, &$1);
                           idxsize=INITIALIDXSIZE;
                           YYABORT;
                         }
                         sign = XSIGN($5-$3);
                         offset = 0;
                         for(r=0; r < $9; r++) {
                           for(i = $3;; i += sign) {
                             ++$$[0]; check_idx(&$$, $$[0]);
                             $$[$$[0]] = i + offset;
                             if(i == $5) break;
                           }
                           offset += $7;
                         }
                        }
        | index ',' B_IDXNUM ':' B_IDXNUM ':' B_IDXNUM
                        {
                         int i, k, count;
                         int sign;

                         count = expandlabel_range_count($3, $5, $7, 1, $1[0]);
                         if(count < 0) {
                           my_free(_ALLOC_ID_, &$1);
                           idxsize=INITIALIDXSIZE;
                           YYABORT;
                         }
                         sign = $5 < $3 ? -1 : 1;
                         for(i=$3, k=1;;i+=sign*$7, k++)
                         {
                          ++$$[0]; check_idx(&$$, $$[0]);
                          $$[$$[0]]=i;
                          if(k >= count) break;
                         }
                        }
        | index ',' B_IDXNUM ':' B_IDXNUM
                        {
                         int i;
                         if(expandlabel_range_count($3, $5, 1, 1, $1[0]) < 0) {
                           my_free(_ALLOC_ID_, &$1);
                           idxsize=INITIALIDXSIZE;
                           YYABORT;
                         }
                         for(i=$3;;i+=XSIGN($5-$3))
                         {
                          ++$$[0]; check_idx(&$$, $$[0]);
                          $$[$$[0]]=i;
                          if(i==$5) break;
                         }
                        }
        | index ',' B_IDXNUM
                        {
                         if(expandlabel_range_count($3, $3, 1, 1, $1[0]) < 0) {
                           my_free(_ALLOC_ID_, &$1);
                           idxsize=INITIALIDXSIZE;
                           YYABORT;
                         }
                          ++$$[0]; check_idx(&$$, $$[0]);
                         $$[$$[0]]=$3;
                        }
;
index_nobracket: B_IDXNUM B_DOUBLEDOT B_IDXNUM B_DOUBLEDOT B_IDXNUM B_DOUBLEDOT B_IDXNUM
                        {
                         /* start .. end .. offset .. repetitions */
                         int r, i, sign, offset;
                         if(expandlabel_range_count($1, $3, 1, $7, 0) < 0) YYABORT;
                         sign = XSIGN($3-$1);
                         $$=my_malloc(_ALLOC_ID_, idxsize*sizeof(int));
                         $$[0]=0;
                         offset = 0;
                         for(r=0; r < $7; r++) {
                           for(i = $1;; i += sign) {
                             ++$$[0]; check_idx(&$$, $$[0]);
                             $$[$$[0]] = i + offset;
                             if(i == $3) break;
                           }
                           offset += $5;
                         }
                        }
	| B_IDXNUM B_DOUBLEDOT B_IDXNUM B_DOUBLEDOT B_IDXNUM
			{
                         int i, k, count;
                         int sign;

                         count = expandlabel_range_count($1, $3, $5, 1, 0);
                         if(count < 0) YYABORT;
                         sign = $3 < $1 ? -1 : 1;
                         $$=my_malloc(_ALLOC_ID_, idxsize*sizeof(int));
                         $$[0]=0;
                         for(i=$1, k=1;;i+=sign*$5, k++)
                         {
                          ++$$[0]; check_idx(&$$, $$[0]);
                          $$[$$[0]]=i;
                          if(k >= count) break;
                         }
			}
	| B_IDXNUM B_DOUBLEDOT B_IDXNUM
                        {
                         int i;
                         if(expandlabel_range_count($1, $3, 1, 1, 0) < 0) YYABORT;
                         $$=my_malloc(_ALLOC_ID_, idxsize*sizeof(int));
                         $$[0]=0;
                         for(i=$1;;i+=XSIGN($3-$1))
                         {
                          ++$$[0]; check_idx(&$$, $$[0]);
                          $$[$$[0]]=i;
                          if(i==$3) break;
                         }
                        }
	| index_nobracket ',' B_IDXNUM B_DOUBLEDOT B_IDXNUM B_DOUBLEDOT B_IDXNUM B_DOUBLEDOT B_IDXNUM
                        {
                         /* start .. end .. offset .. repetitions */
                         int r, i, sign, offset;
                         if(expandlabel_range_count($3, $5, 1, $9, $1[0]) < 0) {
                           my_free(_ALLOC_ID_, &$1);
                           idxsize=INITIALIDXSIZE;
                           YYABORT;
                         }
                         sign = XSIGN($5-$3);
                         offset = 0;
                         for(r=0; r < $9; r++) {
                           for(i = $3;; i += sign) {
                             ++$$[0]; check_idx(&$$, $$[0]);
                             $$[$$[0]] = i + offset;
                             if(i == $5) break;
                           }
                           offset += $7;
                         }
                        }
	| index_nobracket ',' B_IDXNUM B_DOUBLEDOT B_IDXNUM B_DOUBLEDOT B_IDXNUM
                        {
                         int i, k, count;
                         int sign;

                         count = expandlabel_range_count($3, $5, $7, 1, $1[0]);
                         if(count < 0) {
                           my_free(_ALLOC_ID_, &$1);
                           idxsize=INITIALIDXSIZE;
                           YYABORT;
                         }
                         sign = $5 < $3 ? -1 : 1;
                         for(i=$3, k=1;;i+=sign*$7, k++)
                         {
                          ++$$[0]; check_idx(&$$, $$[0]);
                          $$[$$[0]]=i;
                          if(k >= count) break;
                         }
                        }
	| index_nobracket ',' B_IDXNUM B_DOUBLEDOT B_IDXNUM
                        {
                         int i;
                         if(expandlabel_range_count($3, $5, 1, 1, $1[0]) < 0) {
                           my_free(_ALLOC_ID_, &$1);
                           idxsize=INITIALIDXSIZE;
                           YYABORT;
                         }
                         for(i=$3;;i+=XSIGN($5-$3))
                         {
                          ++$$[0]; check_idx(&$$, $$[0]);
                          $$[$$[0]]=i;
                          if(i==$5) break;
                         }
                        }
	| index_nobracket ',' B_IDXNUM
                        {
                         if(expandlabel_range_count($3, $3, 1, 1, $1[0]) < 0) {
                           my_free(_ALLOC_ID_, &$1);
                           idxsize=INITIALIDXSIZE;
                           YYABORT;
                         }
                         ++$$[0]; check_idx(&$$, $$[0]);
                         $$[$$[0]]=$3;
                        }
%%

