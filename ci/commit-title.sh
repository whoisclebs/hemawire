#!/usr/bin/env bash
set -euo pipefail

pattern='^(feat|fix|docs|test|refactor|perf|build|ci|chore|style|revert)(\([[:alnum:]_./-]+\))?!?: [^[:space:]].*$'
if ! [[ "${1:-}" =~ $pattern ]]; then
    echo 'Use a Conventional Commit title such as fix(core): distinguish a missing ID from null' >&2
    exit 1
fi
