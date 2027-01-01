#!/usr/bin/env bash
# Q5: repeat gate A5 for one commit without reusing anything. Clones the commit from GitHub into a temporary
# directory with an empty HOME and TMPDIR, downloads the pinned compiler again, runs qa/gates/rc/run.sh and the
# crash probes, and writes build/release/report.md.
# Usage: qa/release/run.sh <40-hex commit> [ci log]...
# With the logs of the CI jobs of that commit (candidate, conformance matrix, one platform job), the totals are
# compared with them. Needs Git, curl, Clang, wasm-ld, Node and network access. Nothing is tagged or published.
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
commit=${1:?usage: qa/release/run.sh <commit> [ci log]...}
shift
[[ "$commit" =~ ^[0-9a-f]{40}([0-9a-f]{24})?$ ]] || { echo "give the full commit id" >&2; exit 2; }
logs=()
for log in "$@"; do logs+=("$(realpath -- "$log")"); done
repository=${REPOSITORY:-https://github.com/whoisclebs/hemawire.git}
out="$root/build/release"
rm -rf -- "$out"
mkdir -p "$out"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
mkdir "$work/home" "$work/tmp" "$work/tools" "$work/bin"

# Only the system tools, the network proxy and its certificates cross into the new environment.
keep=(HOME="$work/home" TMPDIR="$work/tmp" PATH="$work/bin:$PATH" LANG=C.UTF-8)
for name in HTTPS_PROXY https_proxy NO_PROXY no_proxy SSL_CERT_FILE CURL_CA_BUNDLE GIT_SSL_CAINFO NODE_EXTRA_CA_CERTS; do
    [[ -z "${!name:-}" ]] || keep+=("$name=${!name}")
done
clean() { env -i "${keep[@]}" "$@"; }

clean git clone -q "$repository" "$work/candidate"
cd "$work/candidate"
clean git checkout -q --detach "$commit"

case "$(uname -s)-$(uname -m)" in
    Linux-x86_64) installer=ci/install-blood.sh ;;
    *) installer=qa/gates/rc/install-blood.sh ;;
esac
clean RUNNER_TEMP="$work/tools" GITHUB_PATH="$work/tools/path" "$installer"
compiler="$(tail -n 1 "$work/tools/path")/blood"

# Records how every compiler process ends. A diagnostic exits with 1; a trap or a signal does not.
cat >"$work/bin/blood" <<WRAPPER
#!/usr/bin/env bash
code=0
"$compiler" "\$@" || code=\$?
echo "\$code \$*" >>"$out/blood-exits.log"
exit "\$code"
WRAPPER
chmod +x "$work/bin/blood"

gate=0
clean qa/gates/rc/run.sh || gate=$?
[[ ! -d build/rc ]] || cp -R build/rc "$out/rc"

probes=0
clean "$here/crash.sh" "$work/candidate" 2>&1 | tee "$out/crash.log" || probes=$?

clean node "$here/report.mjs" "$work/candidate" "$out" "$commit" "$gate" "$probes" "${logs[@]}"
