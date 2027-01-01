#!/usr/bin/env bash
# Generates the default datasets, checks them byte for byte, then records reads and processing apart.
set -euo pipefail
cd "$(dirname "$0")"

blood test --frozen
blood run --release hemawire_datasets.main --frozen
(cd out && sha256sum -c --quiet ../checksums.sha256)
{
    ./env.sh
    echo "seed: 20270101"
    echo
    echo "## disk read (page cache), ns"
    blood run --release hemawire_datasets.read.main --frozen
    echo
    echo "## processing, release, input already in memory"
    blood bench --samples 30 --frozen
} | tee out/record.txt
blood --json bench --samples 30 --frozen > out/bench.json
