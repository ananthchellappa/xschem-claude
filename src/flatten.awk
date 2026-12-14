#!/usr/bin/awk -f
#
#  File: flatten.awk
#
#  This file is part of XSCHEM,
#  a schematic capture and Spice/Vhdl/Verilog netlisting tool for circuit
#  simulation.
#  Copyright (C) 1998-2024 Stefan Frederik Schippers
#
#  This program is free software; you can redistribute it and/or modify
#  it under the terms of the GNU General Public License as published by
#  the Free Software Foundation; either version 2 of the License, or
#  (at your option) any later version.
#
#  This program is distributed in the hope that it will be useful,
#  but WITHOUT ANY WARRANTY; without even the implied warranty of
#  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
#  GNU General Public License for more details.
#
#  You should have received a copy of the GNU General Public License
#  along with this program; if not, write to the Free Software
#  Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA 02110-1301 USA
#
# CDL netlist flattener,
# 19-09-1998  Stefan Schippers
#
# Rel. history:
#
# 0.1: 19-09-1998:      parameters, global node declarations recognized.
# 0.2: 27-09-1998:	nodes inside expression are also recognized
#			{value= V(IN)*3+V(A) ....}
# 0.3: 16-11-1998	Bug fixes
# 0.4: 28-03-2003	added ccvs vcvs cccs vccs
#			adapted for xschem netlist
#      30-03-2003       do not expand subcircuit if no .subckt present in netlist


BEGIN{
 # topcell=toupper(ARGV[2])
 # ARGC=2
 first_subckt = 1
 global["0"] = 1 # 0 is always a global reference node
 pathsep="_"
 # issue 2175: the deepest an instance is expanded. xschem itself does not go further down than
 # CADMAXHIER sheets (src/xschem.h); this is several times that, so no design reaches it, and a
 # subcircuit that places itself (which never ended, and filled the disk) stops here with a sentence.
 flat_maxdepth = 200
 nodes["M"]=4; nodes["R"]=2; nodes["D"]=2; nodes["V"]=2
 nodes["I"]=2; nodes["C"]=2; nodes["L"]=2; nodes["Q"]=3
 nodes["E"]=4; nodes["G"]=4; nodes["H"]=2; nodes["F"]=2
 nodes["B"]=2; nodes["S"]=4
 controlblock = 0
}
{
 if(toupper($0) ~ /^[ \t]*\.CONTROL/) controlblock = 1
 # issue 2248: a line that names a file keeps its case (a path in capitals is another file), also
 # where it begins with blanks or tabs. The simulators take every first word that begins .inc as
 # an include line and every one that begins .lib as a lib line, so the test goes by the beginning
 if(controlblock == 0 && toupper($0) !~/^[ \t]*(\.INC|\.LIB|\.WRITE|WRITE)/) $0=toupper($0)
 if(toupper($0) ~ /^[ \t]*\.ENDC/) controlblock = 0
 # allow to specify *.nodes[W]=2 or *.nodes["W"] = 2 metadata in the netlist for additional
 # custom devices nodes specification.
 if($0 ~/^[ \t]*\*\.[ \t]*NODES\["?[^]["]"?\][ \t]*=[ \t]*.*/) {
   n_nodes = $0
   sub(/^.*=[ \t]*/, "", n_nodes)
   n_initial = $0
   sub(/"?\].*/, "", n_initial)
   sub(/^.*\["?/, "", n_initial)
   nodes[n_initial] = n_nodes
 }
 if($0 ~ /^\**\.SUBCKT/ && first_subckt) {
   topcell=$2
   sub(/^\*\*/,"",$0)
 }
 if($0 ~ /^\**\.ENDS/ && first_subckt) {
   first_subckt = 0
   sub(/^\*\*/,"",$0)
 }
 if($0 ~/^\+/) 				# join folded lines
 {
  a[lines-1]=a[lines-1] " " substr($0,2); next
 }

 gsub(/[\t ]*=[\t ]*/, "=")
 a[lines++]=$0
}

END{

 for(j=0;j<lines;j++) a[j] = trim_quoted_spaces(a[j])
 devpattern = "^["
 for(j in nodes) {
   devpattern = devpattern j
 }
 devpattern = devpattern "]"
 for(j=0;j<lines;j++)
 {
  $0=a[j]

  if($1 ~ /\.GLOBAL/)			# get global nodes
   for(i=2;i<=NF;i++) global[$i]=i;
  if($1 ~ /^\.SUBCKT/)			# parse subckts
  {					# subckt["name","first"]= first line
    subname=$2				# subckt["name","last"]=  last line
    subckt[subname,"first"]=j		# subckt["name", "ports"] = # of ports
    for(k=3;k<=NF;k++)			# subckt["name", "port","node"]=
					# port number (1,2,...)
    {
     if($k ~ /=/) break
     subckt[subname,"port",$k]=k-2
    }
    subckt[subname,"ports"]=k-3
    for(;k<=NF;k++)			# subckt["name", "param", "parname"]=
     if($k ~ /=/)			# default value
     {
      split($k,tmp,"=")
      subckt[subname,"param",tmp[1]]=tmp[2]
      subckt[subname,"haspar"]=1	# issue 2247: this subckt has parameters of its own
     }
  }
  if($1 ~ /^\.ENDS/) {
    subckt[subname,"last"]=j
  }
  # issue 2247: the names the .param lines set, cell by cell (see flat_twice())
  if($1 ~ /^\.SUBCKT/) flat_cell = $2
  else if($1 ~ /^\.ENDS/) flat_cell = ""
  else if($1 == ".PARAM" && flat_cell != "") flat_twice_scan()
 }
 flat_twice_read() # issue 2247
 print "** " topcell " flat netlist"
 expand(topcell,"","","")
 flat_held_end() # issue 2247
 print ".end"
 # parameters:
 #	- subckt name to expand
 #	- current path (will be prefixed to inst & node names)
 #	- string of params: par1=val1 par2=val2 par3=val3 ...
 #	- port list to connect the subckt to.

}


# recursive routine!!! private variables must be declared local !!

function expand(name, path, param,ports,   		# func. params
         portlist,portarray,paramlist,j,k,subname,	# local vars
         paramarray,paramarray2,pathname,pathnode, 	# local vars
         instname,parameter,num,line,subname_pos,	# local vars
         parammark,held_ask,held_ctl,samepar,same_ask)	# local vars (issue 2247)
{
 if(path != "")
 {
  pathname=pathsep path ; pathnode=path pathsep
 }
 split(param,paramarray)
 for(k in paramarray)
 {
  split(paramarray[k],parameter,"=")
  paramarray2[parameter[1]]=parameter[2]
  # issue 2247: the names subst_param() is asked to take out of a text (see flat_held_device())
  if(parameter[2] != parameter[1]) parammark[parameter[1]] = " "
 }
 # issue 2247: is there a parameter of this block to look for at all (see flat_held()). Not at
 # the top level: a name there IS the top level's.
 held_ask = ((name SUBSEP "haspar") in subckt)
 for(k in paramarray2) { held_ask = 1; break }
 if(name == topcell) held_ask = 0
 # issue 2247: the parameters whose text the instance line gave as one that names another field
 # of that same line (flat_held_inst() left them for this call)
 split("", samepar)
 same_ask = flat_same_take(samepar)
 split(ports,portarray)
 controlblock = 0
 for(j=subckt[name , "first"]+1;j<subckt[name , "last"];j++)
 {
  if(a[j] ~ /^[ \t]*\.control/) controlblock = 1
  # issue 2247: nothing is said inside a control block, in capitals or small letters
  if(a[j] ~ /^[ \t]*\.[Cc]/ && toupper(a[j]) ~ /^[ \t]*\.CONTROL/) held_ctl = 1
  num=split(a[j],line)
  if(controlblock) {
    print a[j]
  } else if(line[1] ~ /^X/ )
  {
   paramlist = ""; portlist = ""; subname=""
   for(k=num;k>=2;k--)
   {
    if(line[k] ~ /=/)
    {
     split(line[k],parameter,"=")
     if(parameter[2] in paramarray2)
      paramlist= parameter[1] "=" paramarray2[parameter[2]] " " paramlist
     else paramlist= line[k] " " paramlist
    }
    else if(subname=="") {subname=line[k]; subname_pos=k }
    else if( (subname,ports) in subckt && k<=subckt[subname,"ports"]+1)
     portlist = getnode(name,pathnode,portarray,line[k]) " " portlist
    else if(k<subname_pos){
     # 30032003 undefined subcircuit
     portlist = getnode(name,pathnode,portarray,line[k]) " " portlist
    }
   }
   print "*--------BEGIN_" pathnode line[1]_"->" subname

   if( (subname,"first") in subckt && !flat_too_deep(pathnode line[1], subname)) {
     # 30032003 do not expand subcircuit call if undefined subckt (or too deep: issue 2175)
     if(!held_ctl && a[j] ~ /=/) # issue 2247
       flat_held_inst(line, num, name, paramarray2, held_ask, samepar, 1, pathnode line[1], subname)
     flat_held_say("instance " pathnode line[1], name) # issue 2247
     flat_depth++
     expand(subname,pathnode line[1],paramlist,portlist)
     flat_depth--
   } else
   {
    if((held_ask || same_ask) && !held_ctl && a[j] ~ /=/) # issue 2247
      flat_held_inst(line, num, name, paramarray2, held_ask, samepar, 0, "", subname)
    flat_held_say("instance " line[1] pathname, name) # issue 2247
    printf "%s %s %s %s\n",line[1] pathname , portlist, subname, paramlist
   }

   print "*--------END___" pathnode line[1] "->" subname
  }
  else
  {
   if(line[1] ~ devpattern)
   {
    nn = nodes[substr(line[1],1,1)]
    if(a[j] ~ /^[GE].*(VALUE|CUR|VOL)=/) nn = 2 # behavioral VCVS/VCCS have 2 nodes only
    if(held_ask && !held_ctl) flat_held_device(line, num, nn + 2, name, paramarray2, parammark) # issue 2247
    if(same_ask && !held_ctl) flat_same_device(line, num, nn + 2, samepar, paramarray2)
    flat_held_say("instance " line[1] pathname, name)
    printf "%s ",line[1] pathname
    for(k = 2; k <= nn + 1; k++)
     printf "%s ", getnode(name,pathnode,portarray,line[k])
    for(; k<=num;k++)
    {
     if(line[1] ~ /^[FH]/ && k==4)  printf "%s ", line[k] pathname
     else if(line[k] ~ /^(VALUE|VOL|CUR|R|C|L|V|I)=/) {
       # expressions contain spaces, but usually end the line. Concatenate all fields into line[k]
       for(m = k + 1; m <= num; m++) line[k] = line[k] " " line[m]
       printf "%s ",general_sub(subst_param(line[k], paramarray2),name,pathnode,portarray)
       break
     }
     else if(line[k] ~/=/) {
      split(line[k],parameter,"=")
      if(parameter[2] in paramarray2)
       printf "%s ", parameter[1] "=" flat_as_value(paramarray2[parameter[2]])
      else if(name SUBSEP "param" SUBSEP parameter[2] in subckt)
       printf "%s ",parameter[1] "=" flat_as_value(subckt[name,"param",parameter[2]])
      else printf "%s ",line[k]
     }
     else { # if parameter get actual value (an expression with nothing around it: in braces, issue 2247)
       if(line[k] in paramarray2) line[k] = flat_as_word(paramarray2[line[k]])
       else { # try to see if parameter inside quotes or braces
         m = line[k]
         gsub(/[{}']/, "", m)
         if(m in paramarray2) line[k] = flat_as_word(paramarray2[m])
       }
       printf "%s ", line[k]
     }
    }
   }
   else if(line[1] ~/^\.(SAVE|PRINT|PROBE)/) {
     printf "%s ", general_sub(a[j],name,pathnode,portarray)
   }
   else {
     if(!held_ctl) flat_held_other(a[j], line, num, name, paramarray2, path, held_ask) # issue 2247
     printf "%s ", a[j]
   }
   printf "\n"
  }
  if(a[j] ~ /^[ \t]*\.endc/) controlblock = 0
  if(held_ctl && toupper(a[j]) ~ /^[ \t]*\.ENDC/) held_ctl = 0
 }
}

# Each place of a parameter name is replaced once, scanning forward: the value that was put in is
# never searched again, so a parameter handed down under its own name (VTH=VTH, W='W*2') ends
# (issue 2175; before, the search started again from the beginning of the text and never ended).
# The pattern wants a character behind the name, so it is asked of the text with a blank behind
# it: a name that ends the text (R=RV, L=LLP on a MOSFET's line) is put in too (issue 2247).
# A value is put in so that the simulator reads it as ONE value (flat_put_in(), issue 2247).
function subst_param(s, pa,     p, ss, pat)
{
  for(p in pa) {
    ss = ""
    pat = "[^a-zA-Z0-9_]" p "[^=a-zA-Z0-9_]"
    while(match(s " ", pat)) {
      ss = ss substr(s, 1, RSTART)
      ss = ss flat_put_in(ss, pa[p], substr(s, RSTART + RLENGTH - 1))
      s = substr(s, RSTART + RLENGTH - 1)
    }
    s = ss s
  }
  return s
}

# issue 2247: the text that stands for the value v at one place of a parameter's name. t is the
# text ahead of the name, r the text behind it. Both simulators read braces and quotes INSIDE an
# expression as no brackets at all (V(A,B)/{G*2} is V(A,B)/G*2), so a value that is more than
# one number or one name is put in round brackets there, its own braces or quotes taken off
# (quotes inside quotes are refused). These places differ:
# - the whole value of a field (the name right behind the = of a field's name, the end of the
#   text or another field behind it): the value as it is written;
# - one point of a pwl( ... ) list, or of a comma list of a field (IC=AV,AV,0): the simulators
#   take a number or braces there, no brackets;
# - a value that is already one number or one name: as it is, everywhere.
function flat_put_in(t, v, r,     n)
{
  if(flat_one_word(v)) return v
  n = length(t)
  if(substr(t, n, 1) == "=" && substr(t, n - 1, 1) ~ /[A-Za-z0-9_]/ && \
     (r ~ /^[ \t]*$/ || r ~ /^[ \t]+[A-Za-z_][A-Za-z0-9_]*=/)) return flat_as_value(v)
  if(flat_pwl_point(t, r)) return flat_as_word(v)
  if(v ~ /^[(][^()]*[)]$/) return v
  if(v ~ /^[{][^{}]*[}]$/ || v ~ /^'[^']*'$/) v = substr(v, 2, length(v) - 2)
  return "(" v ")"
}

# one number (3K, 1e-6, 10U) or one name, or nothing
function flat_one_word(v)
{
  return (v ~ /^[ \t]*$/ || v ~ /^[A-Za-z_][A-Za-z0-9_]*$/ || \
          v ~ /^([0-9]+[.]?[0-9]*|[.][0-9]+)([Ee][+-]?[0-9]+)?[A-Za-z]*$/)
}

# an expression with nothing around it that keeps it together (1K+2K, G*2, and (1K+2K) where it
# stands as a word): names, numbers, signs and round brackets only; a number with a sign is none
function flat_bare_expr(v)
{
  if(flat_one_word(v) || (v ~ /^[+-]/ && flat_one_word(substr(v, 2)))) return 0
  return (v ~ /^[-+A-Za-z0-9_.(][-+*\/^A-Za-z0-9_.()]*$/ && v ~ /[-+*\/^(]/)
}

# the value as the whole value of a field (R=..., W=...): an expression with nothing around it
# is read in pieces there (R=1K+2K is not 3K), so it gets round brackets
function flat_as_value(v)
{
  if(flat_bare_expr(v) && v !~ /^[(][^()]*[)]$/) return "(" v ")"
  return v
}

# the value as a word of its own (R1 A B 1K+2K, one point of a pwl list): round brackets are
# not read there, braces are
function flat_as_word(v)
{
  if(flat_bare_expr(v)) return "{" v "}"
  return v
}

# is the place one point of a list: of a pwl( ... ) list (the bracket that is open there is
# pwl's, and the name stands alone between commas, blanks or the brackets), or of a comma list
# of a field outside every round bracket (IC=AV,AV,0: the name stands alone, a comma right
# ahead of it or right behind it)
function flat_pwl_point(t, r,     i, c, n, d, at)
{
  if(t !~ /[=,( \t]$/ || (r != "" && r !~ /^[,) \t]/)) return 0
  n = length(t) ; d = 0
  for(i = 1; i <= n; i++) {
    c = substr(t, i, 1)
    if(c == "(") {
      d++
      at[d] = (i > 3 && toupper(substr(t, i - 3, 3)) == "PWL" && substr(t, i - 4, 1) !~ /[A-Za-z0-9_]/)
    }
    else if(c == ")" && d > 0) d--
  }
  if(d > 0) return (at[d] && t !~ /=$/)
  return (t ~ /,$/ || r ~ /^,/)
}

# One sentence of this step: a comment line in the flat netlist where it applies, and once for each
# kind on the error output, where proc netlist (src/xschem.tcl) takes it for the designer. The text
# holds no quote and no brace: src/break.awk turns a switch at each of them for the rest of the file.
function flat_say(kind, text)
{
  print "** flat netlist: " text
  if(!(kind in flat_said)) {
    flat_said[kind] = 1
    print "flat netlist: " text > "/dev/stderr"
  }
}

# Issue 2247. expand() puts a value in only where a field IS the name of a parameter its block was
# given, and subst_param() only inside the fields it knows. Every other name of a parameter of the
# block (one it was given with a value that is not the name itself, or a default nobody handed
# down) that a text written INSIDE the block still holds as a whole word reaches the simulator as
# it is, and a flat netlist has no block any more: the name is read at the top level. That is
# said: one comment line ahead of the line (flat_held_say()) and one sentence for the netlist
# (flat_held_end()). Three more things a flat netlist loses are said the same way: a text that
# names another field of its own instance line, or a parameter its block has by default and the
# line does not give, at each line where it is put in (flat_held_inst(), flat_same_device()); a
# multiplier on the line of an instance that is expanded (flat_held_inst()); a .param line of a
# block that sets a name another cell sets too and some line reads (flat_twice()). The functions
# below only look: no line of the netlist changes by them.
#
# flat_held() notes the names of that kind in the text s, with the field each stands in: a word
# with one = behind it is a field's name (and not a value); field is the name to say until one
# is met. A name the place handed down under itself (W=W, also written in braces or quotes) is the
# level above's and is not noted; nor is a word that is another field of the same line (own: the
# fields of an instance line that stays, which the simulator reads on that line). expand() asks
# only for a block that has parameters, never at the top level and never inside a control block.
function flat_held(blk, pa, s, field, own,     w)
{
  while(match(s, /[A-Za-z0-9_]+/)) {
    w = substr(s, RSTART, RLENGTH)
    s = substr(s, RSTART + RLENGTH)
    if(substr(s, 1, 1) == "=" && substr(s, 2, 1) != "=") { field = w; continue }
    if((w in own) && w != field) continue
    if((w in pa) ? flat_bare(pa[w]) != w : ((blk SUBSEP "param" SUBSEP w) in subckt)) {
      if(!index(held_names " ", " " w " ")) held_names = held_names " " w
      if(field != "" && !index(held_fields " ", " " field " ")) held_fields = held_fields " " field
    }
  }
}

# A value with its braces, quotes and blanks taken off.
function flat_bare(s)
{
  gsub(/[{}' \t]/, "", s)
  return s
}

# Is the text s the number one, however it is written (1, 1.0, 1E0)? A number with a letter behind
# it (1K) is not.
function flat_is_one(s)
{
  return (s ~ /^[+]?([0-9]+[.]?[0-9]*|[.][0-9]+)([Ee][+-]?[0-9]+)?$/ && s + 0 == 1)
}

# An instance line (X). goes: the instance is expanded (inst: its path; its line goes), else the
# line stays as it is. ask: look for the parameters of the enclosing block blk (see flat_held()).
# Looked at whatever the block, the top level included:
# - a line that goes: a field whose text names ANOTHER field given on that same line (the simulator
#   reads that field on the line; a flat netlist has no such line). Nothing is said here: the
#   field is left for the expand() of this instance (flat_same_next), and each line its text is
#   put into gets a comment line (flat_same_device(), and the branch for a line that stays below).
#   A field that names itself (W=W) is the level above's and is not counted, as a name or as a field;
#   nor is a word with a bracket behind it (a function). A word that is no field of the line counts
#   the same way when it is a parameter of the placed block sub_: the simulator takes the default of
#   that block for it, a flat netlist takes it from the block around the line or from the top level
#   (kept with a colon ahead of it).
# - a line that goes and has a multiplier (M=) that is no parameter of its block sub_ and is not the
#   number one (flat_is_one()). A multiplier that is a name (M=MULT, a .param of the top level) is said:
#   the step does not know its value.
function flat_held_inst(line, num, blk, pa, ask, sp, goes, inst, sub_,     k, i, f, v, w, s, t, parameter, own, none)
{
  split("", own) ; split("", none)
  for(k = 2; k <= num; k++)
    if((i = index(line[k], "=")) > 1) own[substr(line[k], 1, i - 1)] = substr(line[k], i + 1)
  if(goes) flat_same_next = ""
  for(k = 2; k <= num; k++) {
    if((i = index(line[k], "=")) < 1) continue
    split(line[k], parameter, "=")
    f = substr(line[k], 1, i - 1) ; v = substr(line[k], i + 1)
    if(!goes) {
      if(f != "" && (parameter[2] in sp)) flat_same_note(parameter[2], sp[parameter[2]], "the value of " f)
      if(ask && !(parameter[2] in pa)) flat_held(blk, pa, line[k], "", own)
      continue
    }
    if(f != "") {
      t = "" ; s = (v ~ /^[0-9.+-]+[A-Z]*$/) ? "" : v # a number names nothing
      while(match(s, /[A-Za-z0-9_]+/)) {
        w = substr(s, RSTART, RLENGTH) ; s = substr(s, RSTART + RLENGTH)
        if(w == f || substr(s, 1, 1) == "(" || index(t ",", "," w ",") || index(t ",", ",:" w ",")) continue
        if(w in own) { if(flat_bare(own[w]) != w) t = t "," w }
        else if((sub_ SUBSEP "param" SUBSEP w) in subckt) t = t ",:" w
      }
      if(t != "") flat_same_next = flat_same_next " " f "=" substr(t, 2) "@" inst
      else if(parameter[2] in sp) flat_same_next = flat_same_next " " f "=" sp[parameter[2]]
      if(f == "M" && !flat_is_one(flat_bare((parameter[2] in pa) ? pa[parameter[2]] : v)) && \
         !((sub_ SUBSEP "param" SUBSEP "M") in subckt))
        held_more[++held_more_n] = "its line gives the multiplier M=" v ", and its block " sub_ " has no" \
          " parameter M. The simulator multiplies the instance by it in the hierarchical netlist; a flat" \
          " netlist does not carry it."
    }
    if(ask && !(parameter[2] in pa)) flat_held(blk, pa, line[k], "", none)
  }
}

# What flat_held_inst() left for the expand() of an instance: sp[<parameter>] = <the names its text
# gives, with commas: another field of the line, or with a colon ahead a parameter of the placed
# block that the line does not give>@<the instance whose line gave it>; sp[" "] keeps their order.
function flat_same_take(sp,     n, i, e, tmp)
{
  n = split(flat_same_next, tmp)
  flat_same_next = ""
  for(i = 1; i <= n; i++) {
    e = index(tmp[i], "=")
    sp[substr(tmp[i], 1, e - 1)] = substr(tmp[i], e + 1)
    sp[" "] = sp[" "] " " substr(tmp[i], 1, e - 1)
  }
  return n
}

# One place where the text of such a parameter p is put in (ftext: which value of the line).
function flat_same_note(p, what, ftext,     tmp, nm, n, i, n1, n2, own, dfl, txt)
{
  split(what, tmp, "@")
  n = split(tmp[1], nm, ",")
  for(i = 1; i <= n; i++) {
    if(substr(nm[i], 1, 1) == ":") { dfl = dfl " " substr(nm[i], 2) ; n2++ }
    else { own = own " " nm[i] ; n1++ }
  }
  txt = ftext " takes " p ", whose text was given on the instance line of " tmp[2] " and names"
  if(n1) txt = txt own ", " (n1 > 1 ? "other fields" : "another field") " of that line"
  if(n1 && n2) txt = txt ", and"
  if(n2) txt = txt dfl ", " (n2 > 1 ? "parameters" : "a parameter") " of its block that the line does not give"
  txt = txt "."
  if(n1) txt = txt " The simulator reads such a name on that line in the hierarchical netlist; a flat netlist" \
    " has no such line."
  if(n2) txt = txt " In the hierarchical netlist the simulator takes the default of the block for a parameter" \
    " the line does not give; a flat netlist takes that name from the block around the line or from the top level."
  held_more[++held_more_n] = txt
}

# A device line, field by field as expand() writes it: where the text of a parameter in sp is put in.
# In a field subst_param() works on, the values go in in the order of the awk's own table (pa, the
# table expand() gives it): the text's name can get the line's own value after the text went in,
# and the netlist is then right. So subst_param() itself is asked, with that same table, what it
# writes for the field, and the place is said only where a name the text gave is still a word of it.
function flat_same_device(line, num, k, sp, pa,     m, n, i, s, parameter, one, ord, out, tmp, nm, nq, q, left)
{
  for(; k <= num; k++) {
    if(line[1] ~ /^[FH]/ && k==4) continue
    if(line[k] ~ /^(VALUE|VOL|CUR|R|C|L|V|I)=/) {
      s = line[k]
      for(m = k + 1; m <= num; m++) s = s " " line[m]
      n = split(sp[" "], ord)
      for(i = 1; i <= n; i++) {
        split("", one) ; one[ord[i]] = " "
        if(subst_param(s, one) != s) {
          out = subst_param(s, pa) " "
          split(sp[ord[i]], tmp, "@") ; nq = split(tmp[1], nm, ",") ; left = 0
          for(q = 1; q <= nq; q++) {
            sub(/^:/, "", nm[q])
            split("", one) ; one[nm[q]] = " "
            if(subst_param(out, one) != out) left = 1
          }
          if(left) flat_same_note(ord[i], sp[ord[i]], "the value of " substr(line[k], 1, index(line[k], "=") - 1))
        }
      }
      return
    }
    if(line[k] ~ /=/) {
      split(line[k], parameter, "=")
      if(parameter[2] in sp) flat_same_note(parameter[2], sp[parameter[2]], "the value of " parameter[1])
      continue
    }
    m = line[k]
    if(!(m in sp)) gsub(/[{}']/, "", m)
    if(m in sp) flat_same_note(m, sp[m], (k == 4 && line[1] ~ /^[RCLVI]/) ? "the value" : "the value of field " k)
  }
}

# A device line, field by field as expand() writes it (k is its first field after the nodes).
# In the fields subst_param() works on, the names it takes out are the ones it puts a value in
# for: pm gives each of them a blank, so what is left of them is what the netlist keeps. A
# default of the block that expand() puts in is looked at as the text it is. The bare value of
# an R, C, L, V or I line (its field 4) is said as the value (the field "=", see flat_held_say()).
function flat_held_device(line, num, k, blk, pa, pm,     m, s, parameter, none)
{
  split("", none)
  for(; k <= num; k++) {
    if(line[1] ~ /^[FH]/ && k==4) continue
    if(line[k] ~ /^(VALUE|VOL|CUR|R|C|L|V|I)=/) {
      s = line[k]
      for(m = k + 1; m <= num; m++) s = s " " line[m]
      flat_held(blk, pa, subst_param(s, pm), "", none)
      return
    }
    if(line[k] ~ /=/) {
      split(line[k], parameter, "=")
      if(parameter[2] in pa) continue
      if((blk SUBSEP "param" SUBSEP parameter[2]) in subckt)
        flat_held(blk, pa, parameter[1] "=" subckt[blk, "param", parameter[2]], "", none)
      else flat_held(blk, pa, line[k], "", none)
      continue
    }
    m = line[k]
    gsub(/[{}']/, "", m)
    if(!(line[k] in pa) && !(m in pa))
      flat_held(blk, pa, line[k], (k == 4 && line[1] ~ /^[RCLVI]/) ? "=" : "field " k, none)
  }
}

# Any other line of a block (.param, .model, a device the step does not know), written as it is.
# Not a comment, and not a line that names a file: its words are a path. A .param line of a block
# is looked at whatever the block (flat_twice()).
function flat_held_other(s, line, num, blk, pa, path, ask,     tw, none)
{
  tw = (blk != topcell && line[1] == ".PARAM")
  if(!ask && !tw) return
  if(s ~ /^[ \t]*\*/ || toupper(line[1]) ~ /^\.(INC|LIB)/) return
  split("", none)
  if(ask) flat_held(blk, pa, substr(s, index(s, line[1]) + length(line[1])), "", none)
  if(tw) flat_twice(line, num)
  flat_held_say("the line " line[1] " inside instance " path, blk)
}

# The names the .param lines of the netlist set, read once ahead of expand() ($0 is such a line of
# the cell flat_cell): a name that two cells set to different texts is noted in flat_pclash. In a
# flat netlist both lines stand at the top level. Whether a line reads such a name: flat_twice_read().
function flat_twice_scan(     i, e, nm)
{
  for(i = 2; i <= NF; i++) {
    e = index($i, "=")
    if(e < 2 || substr($i, e + 1, 1) == "=") continue
    nm = substr($i, 1, e - 1)
    if(nm !~ /^[A-Za-z0-9_]+$/) continue
    if(!(nm in flat_pcell)) { flat_pcell[nm] = flat_cell ; flat_pval[nm] = substr($i, e + 1) }
    else if(flat_pcell[nm] != flat_cell && flat_pval[nm] != substr($i, e + 1)) flat_pclash[nm] = 1
  }
}

# Is a name of flat_pclash read by any line? Both .param lines of such a name stand at the top level
# of a flat netlist, and that changes a value only where some line takes the name. A word with one =
# behind it is a name that is set there (a .param line, a default on a .subckt line, a field of an
# instance or a device) and no read, as in flat_held(): a name that stands nowhere else is not said.
# Every line of the netlist text counts, in capitals, but a comment and a line that names a file
# (its words are a path). Only a line that holds one of the names at all is taken word by word
# (pat: the names, which are letters, digits and _ only, see flat_twice_scan()).
function flat_twice_read(     j, s, w, pat)
{
  for(w in flat_pclash) pat = pat (pat == "" ? "" : "|") w
  if(pat == "") return
  for(j = 0; j < lines; j++) {
    s = toupper(a[j])
    if(s !~ pat || s ~ /^[ \t]*\*/ || s ~ /^[ \t]*\.(INC|LIB)/) continue
    while(match(s, /[A-Za-z0-9_]+/)) {
      w = substr(s, RSTART, RLENGTH) ; s = substr(s, RSTART + RLENGTH)
      if(!(w in flat_pclash) || (w in flat_pread)) continue
      if(substr(s, 1, 1) == "=" && substr(s, 2, 1) != "=") continue
      flat_pread[w] = 1
    }
  }
}

# A .param line of a block, as expand() writes it: each name of flat_pclash it sets that some line
# reads (flat_pread), once for a name.
function flat_twice(line, num,     k, e, nm)
{
  for(k = 2; k <= num; k++) {
    e = index(line[k], "=")
    if(e < 2) continue
    nm = substr(line[k], 1, e - 1)
    if(!(nm in flat_pclash) || !(nm in flat_pread) || (nm in flat_twice_said)) continue
    flat_twice_said[nm] = 1
    held_more[++held_more_n] = "it sets " nm ", and another .param line of the netlist, at the top level or" \
      " in another block, sets " nm " to another text. In a flat netlist both lines stand at the top level," \
      " and the simulator takes one of the two values for both."
  }
}

# The comment lines for what was noted, written ahead of the line they are about: one for the
# names flat_held() noted (the instance, the fields and the names), and one for each other thing
# (held_more). The field "=" is the bare value of an R, C, L, V or I line: said as the value.
function flat_held_say(where, blk,     n, i, tmp, what)
{
  if(held_names == "" && !held_more_n) return
  if(held_names != "") {
    n = split(held_names, tmp)
    what = ""
    if(index(held_fields " ", " = ")) { sub(/ =/, "", held_fields) ; what = " the value" }
    if(held_fields != "") what = what (what != "" ? " and" : "") " the value of" held_fields
    flat_held_put(where, (what != "" ? ":" what : "") (what ~ / and / ? " hold" : " holds") held_names ", " \
      (n > 1 ? "parameters" : "a parameter") " of its block " blk "." \
      " A flat netlist reads such a name at the top level.")
    held_names = "" ; held_fields = ""
  }
  for(i = 1; i <= held_more_n; i++) flat_held_put(where, ": " held_more[i])
  held_more_n = 0
}

# One comment line of issue 2247: the place and what differs there; the first of a netlist ends
# with the cure, which the sentence of flat_held_end() gives too. The text holds no quote and no
# brace (see flat_say()). Every one counts for that sentence.
function flat_held_put(where, text)
{
  gsub(/[{}']/, "", where)
  gsub(/[{}']/, "", text)
  print "** flat netlist: " where text (held_count ? "" : " Cure: untick Options > Netlist format / Symbol mode >" \
    " Flat netlist and make the netlist again.")
  if(!held_count++) held_first = where
}

# The sentence of issue 2247, once for a netlist, on the error output (where proc netlist takes
# it for the designer): how many places have such a comment line, the first of them, how the
# comment lines are found, and the cure. What differs at a place is on its comment line.
function flat_held_end()
{
  if(!held_count) return
  print "flat netlist: at " (held_count > 1 ? held_count " places" : "one place") " this flat netlist can give" \
    " the simulator another value than the hierarchical netlist does, or a name it does not find (" \
    (held_count > 1 ? "the first: " : "") held_first "). " (held_count > 1 ? "Each" : "It") " is marked by a" \
    " comment line in the netlist file that begins with ** flat netlist: and says what differs there." \
    " Cure: untick Options > Netlist format / Symbol mode > Flat netlist and make the netlist again." > "/dev/stderr"
}

# The depth limit of expand() (flat_maxdepth): 1 when the instance must not be expanded. Once the
# limit was reached no instance is expanded any more, so a subcircuit that places itself twice ends too.
function flat_too_deep(inst, subname)
{
  if(flat_too_deep_hit) {
    flat_say("deep", "instance " inst " of " subname " is not expanded: the limit of " flat_maxdepth \
      " levels was reached before it.")
    return 1
  }
  if(flat_depth < flat_maxdepth) return 0
  flat_too_deep_hit = 1
  flat_say("deep", "instance " inst " of " subname " is not expanded: it stands " flat_maxdepth \
    " levels down, deeper than any design (a subcircuit that places itself never ends), and no" \
    " instance after it is expanded either. This flat netlist is NOT complete: make the" \
    " hierarchical netlist, or take the subcircuit out of itself.")
  return 1
}




function getnode(name, path, portarray, node)
# return the full path-name of <node> in subckt <name>
# in path <path>, called with ports <portarray>
{
 sub(/ *$/, "", node)
 sub(/^ */, "", node)
 if(name!=topcell)  		# if we are in top cell, nothing to do
 {
  if(name SUBSEP "port" SUBSEP node in subckt)
    return portarray[subckt[name,"port",node]] 	# <node> is a port,
						#return port mapping
  if(!(node in global)) return path node	# local node
 }
 return node	# if <node> is a top level or global (not a port) just return
}


# expand expressions like: VALUE=3*V(IN)+VA) or I={V(nn,mm) *1e-6}
# substituting node names
function general_sub(string,name,pathnode,portarray,       nod, sss, state, lastc)
{
 state = 0
 while(1) {
   # print "****** " string
   if(state == 0 && match(string, /V\([^(),]*[,)]/)) { # match V(XXX) or V(XXX,
     # print "***** here0"
     lastc = substr(string, RSTART+RLENGTH-1, 1)
     if(lastc == ",") state =1
     nod = substr(string,RSTART+2,RLENGTH-3)
     sss=sss substr(string,1,RSTART-1) "V(" getnode(name,pathnode,portarray,nod) lastc
     string=substr(string,RSTART+RLENGTH)
   } else if(state == 1 && match(string, /[^(),]*[)]/)) { # match YYY) only if state==1
     # print "***** here1"
     nod = substr(string,RSTART,RLENGTH-1)
     sss=sss substr(string,1,RSTART-1) getnode(name,pathnode,portarray,nod) ")"
     string=substr(string,RSTART+RLENGTH)
     state = 0
   } else break
 }
 sss=sss string
 return sss
}

function trim_quoted_spaces(s,                p, m)
{
  p = ""
  while(match(s, /['{][^}']*['}]/)) {
    m = substr(s, RSTART, RLENGTH)
    gsub(/ /, "", m)
    p = p substr(s, 1, RSTART -1) m
    s = substr(s, RSTART + RLENGTH)
  }
  p = p s
  return p
}

