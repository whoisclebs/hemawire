#!/usr/bin/env bash
# Fetch the pinned TOON and JSON suites into build/corpus. Needs Git, Node and
# network access, and no credentials. Nothing fetched is committed.
set -euo pipefail

root=$(git rev-parse --show-toplevel)
out="$root/build/corpus"

for format in toon json; do
    read -r repository revision < <(node -e '
        const source = require(process.argv[1])[process.argv[2]]
        console.log(source.repository, source.revision)
    ' "$root/qa/inventory/sources.json" "$format")
    repo="$out/$format"
    rm -rf -- "$repo"
    git init -q "$repo"
    # The expectations are bytes: never convert line endings.
    git -C "$repo" config core.autocrlf false
    git -C "$repo" fetch -q --depth 1 "$repository" "$revision"
    git -C "$repo" checkout -q FETCH_HEAD
    echo "fetched $format at $revision"
done
