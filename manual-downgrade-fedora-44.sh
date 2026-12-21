#!/bin/sh
# Manual downgrade of "array" package needed for Fedora 44 (as of June 2026)
#
# Supposed to be invoked under docker/ with:
#    sh ./manual-downgrade-fedora-44.sh.
#
# Required command: patch
#
# If your array.sty is unexpectedly new, put array.sty v2.6 under
# $TEXMF_LOCAL_DIR, whose default is your $TEXMFHOME (of kpathsea)
#
# $TEXMF_LOCAL_DIR is created if not there.
#
# If you want to put array.sty v2.6 under $TEXMFLOCAL, you can say:
#
#   TEXMF_LOCAL_DIR=`kpsepand '$TEXMFLOCAL'` sh ./manual-downgrade-fedora-44.sh
#
# (You might need do use sudo ...)
#
# This program is free software; you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation; either version 2 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program; if not, you can access it online at
# http://www.gnu.org/licenses/gpl-2.0.html.
#
# Copyright (C) Akira Yokosawa, 2026

# Fedora 44 or later ?

if grep -q -E -e "Fedora Linux 4[4-6]" /etc/os-release ; then

: ${TEXMF_LOCAL_DIR=`kpsexpand '$TEXMFHOME'`}

# Is TEXMF_LOCAL_DIR writable ?

if [ "$TEXMF_LOCAL_DIR" != "" -a ! -e $TEXMF_LOCAL_DIR ] ; then
    mkdir -p $TEXMF_LOCAL_DIR
fi
if [ "$TEXMF_LOCAL_DIR" != "" -a -w $TEXMF_LOCAL_DIR ] ; then

CDIR=`pwd`

# paper over Fedora 44's mismatching packaging of texlive-tools (array)
# vs latex-base

latex_release=`kpsewhich latexrelease.sty`
latex_ver=`grep -F -A1 -e '\edef\latexreleaseversion' $latex_release | \
	grep -F '{' | \
	sed -E -e 's/[ ]+\{([0-9\-]+)\}/<\1>/' -e 's/\//\-/g'`

array_sty=`kpsewhich array.sty`
array_req_ver=`grep -F -e '\NeedsTeXFormat{LaTeX2e}' $array_sty | \
	tail -n 1 | \
	sed -e 's/\\\\NeedsTeXFormat{LaTeX2e}//' | \
	sed -E -e 's/\[/</' -e 's/\]/>/' -e 's/\//\-/g'`

if [ "$array_req_ver" \> "$latex_ver" ] ; then  # need downgrade
    PATCH=`command -v patch`
    if [ "$PATCH" != "" ] ; then
	mkdir -p $TEXMF_LOCAL_DIR/tex/latex/tools/
	pushd $TEXMF_LOCAL_DIR/tex/latex/tools/
	cp `kpsewhich array-2024-06-01.sty` .
	cp $CDIR/array-sty.patch .
	$PATCH -i array-sty.patch
	mv array-2024-06-01.sty array.sty
	popd
	texhash $TEXMF_LOCAL_DIR
    else
	echo "Please install \"patch\"!"
	exit 1
    fi
fi

# TEXMF_LOCAL_DIR writable ?
else
	echo "$TEXMF_LOCAL_DIR is not writable, exiting..."
	exit 1
fi    
# Fedora 44 or later ?
else
	echo "Not Fedora 44, exiting ..."
	exit 1
fi
