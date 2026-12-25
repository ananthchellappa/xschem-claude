/* File: build_commit.c
 *
 * This file is part of XSCHEM,
 * a schematic capture and Spice/Vhdl/Verilog netlisting simulation environment for VLSI
 * simulation.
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
 * Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307  USA
 */

/* issue 2391: the commit this program was built from, as one short word.
 *
 * src/Makefile compiles this file again whenever another object of the program was compiled
 * and whenever a run-time file of its install list changed (it is the last thing made before
 * the link), and hands it the text build_commit.sh prints:
 * the abbreviated commit of the checkout, with a `+` after it where tracked files under src/
 * differed from that commit, the text given from outside in XSCHEM_COMMIT, or `unknown`.
 * A build that hands nothing over (the CMake build, the Windows project) says `unknown`.
 * No header of the program is read here, so the file compiles alone.
 * doc/claude/issues/2391-*.md */

#ifndef XSCHEM_COMMIT
#define XSCHEM_COMMIT "unknown"
#endif

const char *xschem_build_commit(void)
{
  static const char text[] = XSCHEM_COMMIT;
  return text[0] ? text : "unknown";
}
