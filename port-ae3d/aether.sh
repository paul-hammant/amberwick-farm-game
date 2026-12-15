# aether.sh: sourced by build.sh and run_tests.sh. The Aether this port
# builds with: the pre-release pinned as the submodule ext/aether (std.spec's
# assert_near and optional messages), built in place. AE=... overrides it.
# For now the release on the PATH: the pinned pre-release refuses the ae3d
# pin's aephysics (articulation_dof_count defined twice). AE=$(pwd)/ext/aether/build/ae
# switches to it.
AE=${AE:-ae}
if ! command -v "$AE" >/dev/null 2>&1; then
  echo "No Aether at $AE: build the pinned one with  make -C ext/aether  (or set AE)" >&2
  exit 1
fi
