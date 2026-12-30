#!/bin/bash
# Personal build (autobuild): the squashed tag has no subtree history. The real check ran on
# the full history before squashing; here platform/ must still be the pinned engine's tree.
set -euo pipefail
cd "$(dirname "$0")/../.."
[ "$(git rev-parse HEAD:platform)" = "726882f5e5c7cf2e738e66a371bfbb7c847541c6" ] || { echo "tolkara pin: platform tree changed after import" >&2; exit 2; }
printf '%s\n' "b6aef42988431468d33595fc9bf93c00e84dba4a"
