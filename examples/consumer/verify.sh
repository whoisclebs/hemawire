#!/usr/bin/env bash
# Install each consumer application in a new directory outside this repository, run it and compare its output.
#
#   examples/consumer/verify.sh          the revision written in each package.blood, fetched from GitHub
#   examples/consumer/verify.sh HEAD     a local commit of this clone instead (no GitHub access for HemaWire)
#
# Needs Blood 0.0.30, Clang and Git on PATH. The TOON applications also fetch toon-blood from GitHub.
set -euo pipefail

here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
root=$(git -C "$here" rev-parse --show-toplevel)
revision=""
if [[ $# -gt 0 ]]; then
    revision=$(git -C "$root" rev-parse --verify "$1^{commit}")
    # Blood refuses a transitive file:// dependency without this. It is for local testing only.
    export BLOOD_PKG_ALLOW_LOCAL=1
fi
# The release commit pins its own tag, which GitHub only has after the release. Until then, check this commit.
if [[ -z $revision ]]; then
    tag=$(sed -n 's/^ *tag: "\([^"]*\)".*/\1/p' "$here/json-only/package.blood" | head -n 1)
    if [[ -n $tag ]]; then
        status=0
        git ls-remote --exit-code --tags https://github.com/whoisclebs/hemawire.git "refs/tags/$tag" >/dev/null || status=$?
        case $status in
            0) ;;
            2)
                echo "tag $tag is not published yet: installing HEAD from this clone instead"
                revision=$(git -C "$root" rev-parse HEAD)
                export BLOOD_PKG_ALLOW_LOCAL=1
                ;;
            *) exit "$status" ;;
        esac
    fi
fi
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT

for app in json-and-toon json-only toon-only; do
    echo "== $app"
    mkdir "$work/$app"
    cp "$here/$app"/{package.blood,main.blood,order.blood,expected-output.txt} "$work/$app/"
    cd "$work/$app"
    if [[ -n $revision ]]; then
        sed -i -e "s|https://github.com/whoisclebs/hemawire.git|file://$root|" \
            -e "s/\(rev\|tag\): \"[^\"]*\"/rev: \"$revision\"/" package.blood
    fi
    blood pkg lock
    # An application installs only the adapters it declares.
    for adapter in json toon; do
        if [[ $app == "json-and-toon" || $app == "$adapter-only" ]]; then
            grep -q "\"hemawire_$adapter\"" package.lock
        elif grep -q "\"hemawire_$adapter\"" package.lock; then
            echo "$app: unexpected dependency hemawire_$adapter" >&2
            exit 1
        fi
    done
    blood check --frozen
    blood run shop.main --frozen > output.txt
    diff expected-output.txt output.txt
    cat output.txt
done
echo "ok: 3 applications"
