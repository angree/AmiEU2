#!/bin/sh
# Native MorphOS PPC build of AmiEU2 (the same sources as the 68k one, another compiler).
# Runs in WSL Ubuntu-24 (morphos-cross needs glibc >= 2.36):
#   wsl -d Ubuntu-24 -u root -- sh /mnt/c/temp/amiga_eu2/mos.sh      (mounts I: and calls this)
# Rules (!instrukcje 45-MorphOS-natywny-PPC-2D.md): -fsigned-char is mandatory (char is unsigned on PPC),
# -fno-strict-aliasing -fwrapv (the code was only ever tested at -O1 68k / on the host), never strip.
set -e
REPO=$(cd "$(dirname "$0")/.." && pwd)
WORK=${WORK:-$HOME/eu2-mos}
OBJ=$WORK/obj
DEPLOY=${DEPLOY:-/mnt/c/temp/amiga_eu2/mos}
export PATH=$HOME/.morphos-cross/current/bin:/usr/local/bin:/usr/bin:/bin
[ "$1" = "clean" ] && rm -rf "$WORK"
mkdir -p "$OBJ" "$DEPLOY"
rm -rf "$WORK/src" "$WORK/native"
cp -r "$REPO/src" "$WORK/src"                 # the repo is on a network drive: compile from a local copy
mkdir -p "$WORK/native"; cp "$REPO"/native/*.c "$REPO"/native/*.h "$WORK/native/"

OPT="-O2 -fno-strict-aliasing -fwrapv -fsigned-char -noixemul"
CFLAGS="$OPT -std=gnu99 -Wall -Wno-unused-function -Wno-pointer-sign -Wno-format-truncation -Wno-misleading-indentation -I$WORK/native -I$WORK/src"
GAME="main_amiga pak eui script world calendar events economy military peace diplo ai savegame frontend text sound lightmap mapview mapmode envoys ledger monarchs leaders revolts missions buildings options religion font sprite units ui tutorial"
NAT="amiga_gfx amiga_stack amiga_uclock eu2_sys amiga_audio mos_platform"
OBJS=""; FAIL=""
for f in $GAME; do
	ppc-morphos-gcc $CFLAGS -c "$WORK/src/$f.c" -o "$OBJ/$f.o" 2>"$OBJ/$f.err" || FAIL="$FAIL $f"
	[ -s "$OBJ/$f.err" ] && { echo "--- $f"; cat "$OBJ/$f.err"; } || true
	OBJS="$OBJS $OBJ/$f.o"
done
for f in $NAT; do
	ppc-morphos-gcc $CFLAGS -c "$WORK/native/$f.c" -o "$OBJ/$f.o" 2>"$OBJ/$f.err" || FAIL="$FAIL $f"
	[ -s "$OBJ/$f.err" ] && { echo "--- $f"; cat "$OBJ/$f.err"; } || true
	OBJS="$OBJS $OBJ/$f.o"
done
[ -n "$FAIL" ] && { echo "COMPILE FAILED:$FAIL"; exit 1; }
ppc-morphos-gcc $OPT -o "$WORK/eu2_mos" $OBJS -lm >"$WORK/link.txt" 2>&1 || { cat "$WORK/link.txt"; echo "LINK FAILED"; exit 1; }
file "$WORK/eu2_mos" | grep -q PowerPC || { file "$WORK/eu2_mos"; echo "NOT PowerPC"; exit 1; }
cp "$WORK/eu2_mos" "$DEPLOY/eu2_mos"          # never strip
python3 "$REPO/tools/mkicon.py" "$DEPLOY/eu2_mos.info" game > /dev/null || { echo "ICON FAILED"; exit 1; }
ls -l "$DEPLOY/eu2_mos" "$DEPLOY/eu2_mos.info"; echo "built eu2_mos"
