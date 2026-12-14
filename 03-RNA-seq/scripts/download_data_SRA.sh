#!/usr/bin/env bash
set -euo pipefail
threads=${THREADS:-4}
mkdir -p work
mkdir work/raw
for number in {164..171}; do
    id="SRR33243$number"
    suffix=$(printf '%03d' "$((number % 100))")
    base="https://ftp.sra.ebi.ac.uk/vol1/fastq/SRR332/$suffix/$id"
    for mate in 1 2; do
        file="${id}_${mate}.fastq.gz"
        curl --fail --location --retry 3 "$base/$file" -o "work/raw/$file.part"
        gzip -t "work/raw/$file.part"
        mv "work/raw/$file.part" "work/raw/$file"
    done
done
