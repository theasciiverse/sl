#!/bin/sh
# Builds sl. Linux: run inside alpine:3.22 for a fully static binary
# (ncurses linked in); macOS: run on the runner with CC_ARCH set to x86_64
# or arm64, linking the system's ncurses. Other Linux (local testing)
# links ncursesw shared.
#   docker run --rm -v "$PWD":/src -w /src alpine:3.22 sh asciiverse/build.sh
# Leaves ./sl. Upstream's Makefile is one cc line with -lncurses fixed in
# it, so the same line is run here with this platform's libraries.
set -eu
if [ -n "${MSYSTEM:-}" ]; then
  # Windows (MSYS2): PDCurses in the console (asciiverse/win-pdcurses.sh),
  # linked statically; sl.c needs no change
  sh asciiverse/win-pdcurses.sh
  pdc=$(cygpath -m "$PWD/build/pdcurses")
  rm -f sl.exe
  "${CC:-cc}" -std=gnu11 -O2 -Wall -DPDC_WIDE -DPDC_FORCE_UTF8 -I"$pdc" -static \
    -o sl.exe sl.c "$pdc/pdcurses.a"
  strip sl.exe
  exit 0
elif [ -f /etc/alpine-release ]; then
  apk add --no-cache build-base ncurses-dev ncurses-static >/dev/null
  libs="-static -lncursesw"
elif [ "$(uname)" = Darwin ]; then
  libs="-lncurses"
else
  libs="-lncursesw"
fi
cc="cc${CC_ARCH:+ -arch $CC_ARCH}"
rm -f sl
$cc -O2 -Wall -o sl sl.c $libs
strip sl
