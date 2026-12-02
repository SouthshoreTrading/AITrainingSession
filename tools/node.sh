#!/bin/sh
# Runs the session's own Node.js (installed by setup into .tools/).
ROOT=$(cd "$(dirname "$0")/.." && pwd)
NODE="$ROOT/.tools/node/bin/node"
if [ ! -x "$NODE" ]; then
  echo "FAIL: The session tools are not installed yet."
  echo "Fix: run ./setup.sh first."
  exit 1
fi
PATH="$ROOT/.tools/node/bin:$PATH"
export PATH
exec "$NODE" --disable-warning=ExperimentalWarning "$@"
