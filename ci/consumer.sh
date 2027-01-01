#!/usr/bin/env bash
# Check both README snippets against this commit, outside the workspace.
set -euo pipefail

root=$(git rev-parse --show-toplevel)
revision=$(git rev-parse HEAD)
project=$(mktemp -d)
trap 'rm -rf -- "$project"' EXIT
cd "$project"

read_blood_block() {
    awk -v marker="<!-- $1 -->" '
        $0 == marker { marked=1; next }
        marked && /^```blood$/ { code=1; next }
        code && /^```$/ { exit }
        code { print }' "$root/README.md"
}

read_blood_block manifest | sed \
    -e "s|https://github.com/whoisclebs/hemawire.git|file://$root|" \
    -e "s/branch: \"main\"/rev: \"$revision\"/" > package.blood
grep -Fq "file://$root" package.blood
grep -Fq "$revision" package.blood
read_blood_block demo > main.blood
test -s main.blood
blood pkg lock
blood check --frozen
blood test --frozen
