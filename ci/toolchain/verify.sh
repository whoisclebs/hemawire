#!/usr/bin/env bash
# Verify the pinned toolchain, each workspace member and the adapter isolation.
# Run from anywhere inside the checkout with the pinned Blood on PATH.
set -euo pipefail

root=$(git rev-parse --show-toplevel)
cd "$root"

pinned=$(sed -n 's/^[[:space:]]*toolchain: "\([^"]*\)".*/\1/p' workspace.blood)
actual=$(blood --version)
echo "$actual"
if [[ "$actual" != "blood $pinned "* ]]; then
    echo "Expected Blood $pinned" >&2
    exit 1
fi

blood pkg graph --frozen
for member in core json toon examples; do
    echo "== $member"
    blood check "$member" --frozen
    blood test "$member" --frozen
done
# The consumer example has no tests. `ci/check.sh` runs it and compares its output.
blood check examples/orders --frozen

# The consumer declares only the core, so it must not resolve either adapter.
copy=$(mktemp -d)
trap 'rm -rf -- "$copy"' EXIT
cp -R workspace.blood package.lock core json toon examples "$copy"
cd "$copy"
for adapter in hemawire_json hemawire_toon; do
    printf 'namespace orders\n\npub fn leak() -> i64 { %s.missing() }\n' "$adapter" > examples/leak.blood
    if output=$(blood check examples 2>&1); then
        echo "examples unexpectedly resolved $adapter" >&2
        exit 1
    fi
    # The refusal has to be about the adapter's name. Blood 0.0.30 words it differently when another member,
    # here `examples/orders`, does depend on that adapter.
    grep -F "rejected unbound_name: $adapter" <<<"$output" > /dev/null || {
        echo "$output" >&2
        exit 1
    }
    echo "isolation ok: examples cannot reach $adapter"
done
