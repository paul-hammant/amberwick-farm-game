#!/bin/sh
# build-script.sh: RexxAE (the submodule ext/rexxae) as a library, and the
# runner that speaks Rexx to the farm's command queue, to build/farm-script.
# The game itself does not link RexxAE.
cd "$(dirname "$0")"
. ./aether.sh
root=$PWD
case "$(uname -s)" in Darwin) lib=librexxae.dylib ;; *) lib=librexxae.so ;; esac
mkdir -p build/rexxae
if [ ! -f ext/rexxae/src/engine.ae ]; then
  echo "No RexxAE: git submodule update --init ext/rexxae" >&2; exit 1
fi
(cd ext/rexxae && "$AE" build --emit=lib src/engine.ae -o "$root/build/rexxae/$lib") 2>&1 | tail -1
"$AE" build src/farm_script.ae --lib "$root/build/rexxae" -o build/farm-script 2>&1 | grep -v '^Overriding' > build/last-script-build.log
if grep -q "Compilation failed\|error\[" build/last-script-build.log; then cat build/last-script-build.log; exit 1; fi
tail -1 build/last-script-build.log
