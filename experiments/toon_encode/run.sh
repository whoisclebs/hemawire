#!/usr/bin/env bash
# Fetches the TOON 4.4 encode cases at the pinned commit, then runs this experiment with Blood 0.0.30.
set -euo pipefail
cd "$(dirname "$0")"

spec=$(mktemp -d)
trap 'rm -rf -- "$spec"' EXIT
git -C "$spec" init -q
git -C "$spec" fetch -q --depth 1 https://github.com/toon-format/spec d09c3d33e37389345a74bd96981eb96dd9be6c5e
git -C "$spec" checkout -q FETCH_HEAD
rm -rf fixtures
cp -R "$spec/tests/fixtures/encode" fixtures

blood check
blood lint
blood test --show-output
