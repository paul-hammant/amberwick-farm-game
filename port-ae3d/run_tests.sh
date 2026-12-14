#!/bin/sh
# run_tests.sh: build and run every suite in tests/. Stops at the first failure.
cd "$(dirname "$0")"
mkdir -p build
for t in tests/test_*.ae; do
  name=$(basename "$t" .ae)
  ae build "$t" --lib src -o "build/$name" 2>&1 | grep -E "^error|-->" && exit 1
  "./build/$name" | tail -1 || exit 1
done
