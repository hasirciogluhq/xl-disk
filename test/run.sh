#!/usr/bin/env bash
# Runs the `@test` functions of src and every test/*.test.xl, then compares what each examples/*.xl prints with test/<name>.out.
#   test/run.sh [xlc] [stdlib dir]        (defaults: $XLC, else `xlc` on PATH; $XLANG_STD)
set -u
root=$(cd "$(dirname "$0")/.." && pwd)
# Git Bash on Windows: xlc is a Windows program and needs `D:/a/...`, not `/d/a/...`.
command -v cygpath >/dev/null 2>&1 && root=$(cygpath -m "$root")
xlc=${1:-${XLC:-xlc}}
std=${2:-${XLANG_STD:?the stdlib directory: test/run.sh <xlc> <std> or XLANG_STD}}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
exe=; case "$(uname -s)" in MINGW* | MSYS* | CYGWIN*) exe=.exe ;; esac
pass=0; fail=0

# check NAME SOURCE [xlc flags...]: builds and runs a program in the work directory; its output must be test/NAME.out, if there is one.
check() {
  local name=$1 src=$2 out code want=$root/test/$1.out; shift 2
  if ! "$xlc" "$src" -M "std=$std" --import std -M "github.com/hasirciogluhq/xl-disk=$root/src" -DfeatureDefaultAllocator=true \
    "$@" -o "$work/$name$exe" 2>"$work/$name.err"; then
    echo "FAIL [$name] build"; cat "$work/$name.err"; fail=$((fail + 1)); return
  fi
  out=$(cd "$work" && "./$name$exe" 2>&1); code=$?
  if [ "$code" = 0 ] && { [ ! -f "$want" ] || [ "$(tr -d '\r' <<<"$out")" = "$(tr -d '\r' <"$want")" ]; }; then
    echo "ok   [$name]"; pass=$((pass + 1))
  else
    echo "FAIL [$name] exit $code"; echo "$out"; fail=$((fail + 1))
  fi
}

check inline "$root/src/index.xl" --test
for src in "$root"/test/*.test.xl "$root"/examples/*.xl; do check "$(basename "$src" .xl)" "$src"; done

echo "$pass passed, $fail failed"
[ "$fail" = 0 ]
