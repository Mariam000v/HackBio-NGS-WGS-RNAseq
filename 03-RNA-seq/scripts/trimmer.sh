#!/usr/bin/env bash
set -euo pipefail
threads=${THREADS:-4}
mkdir work/trim work/qc
mkdir work/qc/{raw,trimmed,fastp}
for id in SRR33243{164..171}; do
    r1="work/raw/${id}_1.fastq.gz"
    r2="work/raw/${id}_2.fastq.gz"
    fastqc -o work/qc/raw "$r1" "$r2"
    fastp -i "$r1" -I "$r2" -w "$threads" -q 20 -u 30 -n 10 -l 50 \
        -o "work/trim/${id}_1.trimmed.fastq.gz" -O "work/trim/${id}_2.trimmed.fastq.gz" \
        -h "work/qc/fastp/$id.html" -j "work/qc/fastp/$id.json"
    fastqc -o work/qc/trimmed "work/trim/${id}_"{1,2}.trimmed.fastq.gz
done
multiqc work/qc -o work/multiqc
