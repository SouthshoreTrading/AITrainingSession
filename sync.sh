#!/bin/sh
exec "$(dirname "$0")/tools/node.sh" "$(dirname "$0")/tools/sync.ts" "$@"
