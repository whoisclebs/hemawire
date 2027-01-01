#!/usr/bin/env bash
# Property tests across formats (Q4). Run from anywhere in the repository with Blood and Clang on PATH.
# SEEDS sets the size of the VM sweep (default 500; the recorded run used 3000).
set -euo pipefail

root=$(git rev-parse --show-toplevel)
cd "$root"
# A throwaway workspace: `qa/properties` is not a member of the repository workspace.
work=$(mktemp -d)
toolchain=$(sed -n 's/^[[:space:]]*toolchain: "\([^"]*\)".*/\1/p' workspace.blood)

cp -R core json toon qa/properties package.lock "$work/"
cp qa/replays/*.blood "$work/properties/"
printf 'Workspace {\n    toolchain: "%s"\n    members: ["core", "json", "toon", "properties"]\n}\n' "$toolchain" >"$work/workspace.blood"

cd "$work"
blood pkg fetch
blood check

echo "== VM: seeded tapes (shrinking), fixed-seed census and replays"
blood test properties --seeds "0:${SEEDS:-500}"
echo "== native: fixed-seed census and replays (seeded tapes need the VM)"
blood test properties -k census -k replay --engine native --show-output

echo "== negative controls: a wrong expectation must fail with a seed and a reduced input"
control() {
    local file=$1 from=$2 to=$3 name=$4 out
    cp "properties/$file" "$work/$file.orig"
    sed -i "s/$from/$to/" "properties/$file"
    if cmp -s "properties/$file" "$work/$file.orig"; then
        echo "FAIL: the control did not change $file"
        exit 1
    fi
    if out=$(blood test properties -k "$name" --seeds 0:200 2>&1); then
        echo "FAIL: '$name' passed with a wrong expectation"
        exit 1
    fi
    for needle in 'seed=' 'reduced: bt1_'; do
        if ! grep -qF -- "$needle" <<<"$out"; then
            echo "FAIL: no '$needle' in the report:"
            echo "$out"
            exit 1
        fi
    done
    grep -E '^ *fail |^(typed )?(TOON|defaults)|reduced: ' <<<"$out" | cut -c1-240
    cp "$work/$file.orig" "properties/$file"
}
control dynamic.blood 'let expected = canonical(value)' 'let expected = value.clone()' 'dynamic values keep'
control typed.blood 'leaf.count = 7$' 'leaf.count = 8' 'omitted keys read'
echo "properties: ok"
