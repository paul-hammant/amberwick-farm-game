#!/bin/sh
# script.sh: a Rexx program steering the farm (farm.remote, by RexxAE).
#
#   ./script.sh scripts/first-sale.rexx         a hidden game, the program, then quit
#   ./script.sh --show scripts/first-sale.rexx  the same in a window, to watch
#   ./script.sh --live                          a window left running, to steer by hand:
#   ./build/farm-script build/commands -e 'ADDRESS FARM; "goto stall"; SAY RESULT'
#
# Extra NAME=value arguments go to the game (AMBERWICK_HOUR=20, AMBERWICK_ALL=1).
cd "$(dirname "$0")"
show=0; live=0; envs=""
while [ $# -gt 0 ]; do
  case "$1" in
    --show) show=1 ;;
    --live) live=1; show=1 ;;
    *=*) envs="$envs $1" ;;
    *) break ;;
  esac
  shift
done
[ -x build/amberwick ] || ./build.sh || exit 1
[ -x build/farm-script ] || ./build-script.sh || exit 1
dir=build/commands
[ $live = 1 ] || dir=build/commands-$$
rm -rf "$dir"; mkdir -p "$dir"
hidden="AE3D_HIDDEN=1"; [ $show = 1 ] && hidden=""
env $envs $hidden AMBERWICK_COMMANDS="$dir" AE3D_ROOT=ext/ae3d ./build/amberwick > "$dir/game.log" 2>&1 &
game=$!
if [ $live = 1 ]; then
  echo "The farm is running (pid $game). Steer it with:"
  echo "  ./build/farm-script $dir -e 'ADDRESS FARM; \"goto stall\"; SAY RESULT'"
  exit 0
fi
./build/farm-script "$dir" "$@"
status=$?
./build/farm-script "$dir" -e 'ADDRESS FARM; "quit"' > /dev/null 2>&1
wait $game 2>/dev/null
rm -rf "$dir"
exit $status
