#!/usr/bin/env bash
# Builds native/mkraster.cpp into native/libmkraster.{so,dylib,dll} for this machine.
# MK_CXX overrides the compiler, MK_ARCH overrides the macOS architecture.
set -e
here=$(cd "$(dirname "$0")/.." && pwd)
# the mkr2 record is generated from native/mkr2_layout.json (scripts/gen_abi.py): refuse to compile a
# header that is not what the definition says, so a hand edit fails the build and not a frame
python3 "$here/scripts/gen_abi.py" --check
src="$here/native/mkraster.cpp $here/native/mkrnative.cpp"
cxx=${MK_CXX:-}
case "$(uname -s)" in
  Linux*)
    [ -n "$cxx" ] || cxx=g++
    out="$here/native/libmkraster.so"
    "$cxx" -std=c++17 -O2 -fPIC -shared -ffp-contract=off -o "$out" $src
    ;;
  Darwin*)
    [ -n "$cxx" ] || cxx=clang++
    arch=${MK_ARCH:-$(uname -m)}
    out="$here/native/libmkraster.dylib"
    "$cxx" -std=c++17 -O2 -dynamiclib -ffp-contract=off -arch "$arch" -o "$out" $src
    ;;
  MINGW*|MSYS*|CYGWIN*)
    [ -n "$cxx" ] || cxx=g++
    out="$here/native/mkraster.dll"
    "$cxx" -std=c++17 -O2 -shared -static-libgcc -static-libstdc++ -ffp-contract=off -o "$out" $src
    ;;
  *)
    echo "build_native: unsupported platform $(uname -s)" >&2
    exit 1
    ;;
esac
echo "built $out"
