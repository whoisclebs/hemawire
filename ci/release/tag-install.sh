#!/usr/bin/env bash
# Install by release tag, in new directories outside the repository.
#
#   ci/release/tag-install.sh rehearse vX.Y.Z    before the release: tag a throwaway clone of HEAD and install from it
#   ci/release/tag-install.sh published vX.Y.Z   after the release: install from the tag on GitHub
#
# Neither mode creates a tag in this repository or on GitHub. Needs Blood 0.0.30, Clang, Git, Node and network access.
set -euo pipefail

mode=${1:?usage: ci/release/tag-install.sh rehearse|published vX.Y.Z}
tag=${2:?usage: ci/release/tag-install.sh rehearse|published vX.Y.Z}
root=$(git rev-parse --show-toplevel)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
export BLOOD_PKG_CACHE="$work/cache"
url=https://github.com/whoisclebs/hemawire.git

case $mode in
    rehearse)
        git clone -q "$root" "$work/clone"
        cd "$work/clone"
        git checkout -q --detach "$(git -C "$root" rev-parse HEAD)"
        if grep -q 'tag: "' examples/consumer/json-only/package.blood; then
            grep -qF "tag: \"$tag\"" examples/consumer/json-only/package.blood
        else
            node ci/release/pin-tag.mjs "$tag"
            git -c user.name=rehearsal -c user.email=rehearsal@localhost commit -qam rehearsal
        fi
        git tag -f "$tag" >/dev/null
        url="file://$work/clone"
        export BLOOD_PKG_ALLOW_LOCAL=1
        ;;
    published)
        git clone -q --depth 1 --branch "$tag" "$url" "$work/clone"
        # The tag's own files have to name the tag, and its packages its version.
        for manifest in "$work"/clone/examples/consumer/*/package.blood; do grep -qF "tag: \"$tag\"" "$manifest"; done
        for package in core json toon; do grep -qF "version: \"${tag#v}\"" "$work/clone/$package/package.blood"; done
        ;;
    *)
        echo "unknown mode: $mode" >&2
        exit 2
        ;;
esac

for app in json-and-toon json-only toon-only; do
    echo "== $app at $tag"
    mkdir "$work/$app"
    cp "$work/clone/examples/consumer/$app"/{package.blood,main.blood,order.blood,expected-output.txt} "$work/$app/"
    cd "$work/$app"
    sed -i "s|https://github.com/whoisclebs/hemawire.git|$url|" package.blood
    blood pkg lock
    grep -qF "$tag" package.lock
    blood check --frozen
    blood run shop.main --frozen >output.txt
    diff expected-output.txt output.txt
done
echo "ok: 3 applications installed by tag $tag ($mode)"
