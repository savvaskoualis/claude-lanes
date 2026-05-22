#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
shellcheck -s bash \
  bin/lane bin/board bin/dispatch bin/deferred \
  hooks/*.sh \
  lib/*.sh \
  install.sh \
  tests/shellcheck.sh tests/smoke/*.sh
echo "shellcheck: clean"
