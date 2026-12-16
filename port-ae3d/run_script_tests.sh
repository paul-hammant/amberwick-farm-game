#!/bin/sh
# run_script_tests.sh: the Rexx programs in tests/rexx, each against a
# hidden game of its own (script.sh). A program says what failed by its
# exit code: the EXIT on the line that did not hold.
cd "$(dirname "$0")"
./build.sh > /dev/null || { echo "the game did not build"; exit 1; }
./build-script.sh > /dev/null || { echo "farm-script did not build"; exit 1; }
for t in tests/rexx/*.rexx; do
  name=$(basename "$t" .rexx)
  ./script.sh "$t" > "build/rexx-$name.log" 2>&1
  status=$?
  if [ $status -ne 0 ]; then
    cat "build/rexx-$name.log"
    echo "rexx/$name: FAILED, exit $status (grep 'EXIT $status' $t)"
    exit 1
  fi
  echo "rexx/$name: passing"
done
echo "all Rexx programs passed"
