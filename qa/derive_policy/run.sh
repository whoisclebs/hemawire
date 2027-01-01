#!/usr/bin/env bash
# Gate D3: a consumer package exercises every field attribute, then schemas that must fail to
# compile. They are assembled outside the repository, so the root workspace stays unchanged.
# Run with Blood on PATH, and Clang for the native test.
set -euo pipefail

gate=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$gate/../.." && pwd)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
toolchain=$(sed -n 's/^[[:space:]]*toolchain: "\([^"]*\)".*/\1/p' "$root/workspace.blood")

cp -R "$root/core" "$gate/consumer" "$work/"
printf 'Workspace {\n    toolchain: "%s"\n    members: ["core", "consumer"]\n}\n' "$toolchain" >"$work/workspace.blood"
cd "$work"

echo '== attribute behaviour from another package'
blood pkg lock
blood check --frozen
blood test consumer --frozen
blood test consumer --engine native --frozen

echo '== a wide model stays within the deriver step budget'
{
    printf 'namespace policy_consumer\n\n@hemawire.Model(rename_all: "camelCase")\n@derive(hemawire.Model)\npub struct Wide {\n'
    for i in $(seq 1 100); do
        printf '    @hemawire.Model(alias: "a%s")\n    pub a_rather_long_field_name_%s: u64 = 1\n' "$i" "$i"
    done
    printf '}\n'
} >consumer/wide.blood
blood check --frozen

echo '== a model with 175 required fields stays within the deriver step budget'
{
    printf 'namespace policy_consumer\n\n@derive(hemawire.Model)\npub struct Wide {\n'
    for i in $(seq 1 175); do
        printf '    pub a%s: u64\n' "$i"
    done
    printf '}\n'
} >consumer/wide.blood
blood check --frozen
rm consumer/wide.blood

echo '== refused attributes'
# Each line of a case file is one refused struct body; the second argument is the message.
expect() {
    printf 'namespace policy_consumer\n\n@derive(hemawire.Model)\npub struct Invalid {\n%s\n}\n' \
        "$(cat "$gate/invalid/$1.blood.in")" >consumer/invalid.blood
    if out=$(blood check --frozen 2>&1); then
        echo "FAIL $1: compiled"
        exit 1
    fi
    if ! grep -qF -- "$2" <<<"$out"; then
        echo "FAIL $1: expected '$2', got:"
        echo "$out"
        exit 1
    fi
    echo "ok $1: $2"
}

expect empty-alias 'alias must not be empty'
expect alias-repeats-name 'alias of `id` repeats its external name `id`'
expect alias-over-field 'fields `id` and `other` use the external name `id`'
expect field-over-alias 'fields `first` and `second` use the external name `second`'
expect alias-over-alias 'fields `first` and `second` use the external name `old`'
expect skip-without-default 'skipped field `secret` needs a replacement value'
expect skip-with-alias '`skip` on `secret` cannot be combined with `rename`, `alias` or `omit_none`'
expect skip-with-rename '`skip` on `secret` cannot be combined with `rename`, `alias` or `omit_none`'
expect omit-none-not-option '`omit_none` on `id` needs an `Option` field'
expect omit-none-with-default '`omit_none` on `note` cannot be combined with a default'
expect nested-option-default '`Option<Option<T>>` is ambiguous on the wire'
expect rename-all-on-field '`rename_all` goes on the struct, not on the field `id`'

# These attributes sit above the struct, so a case file holds the whole declaration.
expect_header() {
    { printf 'namespace policy_consumer\n\n'; cat "$gate/invalid/$1.blood.in"; } >consumer/invalid.blood
    if out=$(blood check --frozen 2>&1); then
        echo "FAIL $1: compiled"
        exit 1
    fi
    if ! grep -qF -- "$2" <<<"$out"; then
        echo "FAIL $1: expected '$2', got:"
        echo "$out"
        exit 1
    fi
    echo "ok $1: $2"
}

expect_header rename-all-collision 'fields `user_id` and `userId` use the external name `userId`'
expect_header rename-all-over-rename 'fields `first` and `user_id` use the external name `userId`'
expect_header rename-all-unknown 'unknown `rename_all` rule `camel`'
expect_header rename-all-empty 'unknown `rename_all` rule ``'
expect_header rename-on-struct '`rename` goes on a field or variant'
expect_header rename-all-no-words '`rename_all` leaves `__` without a name'
