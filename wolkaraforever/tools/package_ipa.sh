#!/bin/bash
# Build the unsigned generic TolkaraDiagnostics .ipa for External JIT (sideloaded, for
# example with SideStore): prepare the tree, then run the platform's own packaging
# script against it. Only our own code goes in - never application code.
set -euo pipefail
cd "$(dirname "$0")/../.."
. wolkaraforever/tools/env.sh
wolkaraforever/tools/prepare.sh
ROOT=$PWD
cd build/platform
tools/package_ipa.sh "$@"
# Fork fix: the release workflow uploads the .ipa from the repository root.
case "${1:-}" in /*|"") ;; *) [ -f "$1" ] && cp -f "$1" "$ROOT/$1" ;; esac
